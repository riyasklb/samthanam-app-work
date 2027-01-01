import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'help.dart';
import 'lawyers.dart';
import 'mediator.dart';
import 'vault.dart';

/// Lejit's test server. Real people use the other one.
const devServer = String.fromEnvironment(
  'LEJIT_DEV',
  defaultValue: 'https://dev.api.lejit.ai/v2/backend/api',
);

/// The only lawyer a real request may go to while testing: the id of their
/// account (`createdBy._id` in the lawyer list). A booking on the test server
/// emails the lawyer for real, so any other lawyer gets a made-up answer.
const testLawyer = String.fromEnvironment('TEST_LAWYER');

/// Lejit's own login and booking, unchanged. The rest still comes from
/// [_others].
class LejitHelp implements LegalHelp {
  LejitHelp({
    required String server,
    required Vault vault,
    required LegalHelp others,
    http.Client? client,
    this.onlyLawyer = testLawyer,
    this.referral = const String.fromEnvironment('REFERRAL'),
  }) : _server = server,
       _vault = vault,
       _others = others,
       _client = client ?? http.Client() {
    // Take this away only when it is time to go live.
    if (Uri.parse(server).host == 'api.lejit.ai') {
      throw UnsupportedError('Login and booking use the test server only.');
    }
  }

  static const _wait = Duration(seconds: 25);
  static const _key = 'lejit_session';

  final String _server, onlyLawyer;

  /// Marks the people who joined through this app. Empty when not set.
  final String referral;
  final Vault _vault;
  final LegalHelp _others;
  final http.Client _client;

  /// Accounts made here that still wait for their first code.
  final _joining = <String, String>{};

  /// Also kept here, for a phone whose safe storage doesn't work.
  String? _session;

  @override
  bool isSample(Part part, {Lawyer? lawyer}) => switch (part) {
    Part.signIn => false,
    Part.visit => !_mayAsk(lawyer),
    Part.notice || Part.opinion || Part.court => _others.isSample(part),
  };

  bool _mayAsk(Lawyer? lawyer) =>
      onlyLawyer.isNotEmpty && lawyer?.account == onlyLawyer;

  // Signing in.

  @override
  Future<bool> sendCode(String mobile) async {
    final answer = await _post('/auth/login/send-otp', {
      'mobile': '+91$mobile',
    });
    switch (answer.status) {
      case 200:
        _joining.remove(mobile);
        return true;
      case 404:
        return false;
      case 403 when answer.body['requiresOTPVerification'] == true:
        // Somebody started with this number and never finished. If it is not an
        // ordinary person's account, joining would change what it is. That
        // must never happen to a lawyer's account.
        if (answer.body['userRole'] != 'citizen') {
          throw const HelpException(HelpTrouble.otherAccount);
        }
        return false;
      case 403:
        throw const HelpException(HelpTrouble.blocked);
      default:
        throw const HelpException(HelpTrouble.service);
    }
  }

  @override
  Future<void> join(Person person) async {
    final body = {
      'firstName': person.first,
      'lastName': person.last,
      'mobile': '+91${person.mobile}',
      'role': 'citizen',
    };
    var answer = await _post('/auth/signup/send-otp', {
      ...body,
      if (referral.isNotEmpty) 'referralCode': referral,
    });
    if (answer.status == 400 && referral.isNotEmpty) {
      // A wrong code of ours must not keep anybody out.
      answer = await _post('/auth/signup/send-otp', body);
    }
    if (answer.status == 409) {
      // They have an account after all.
      if (await sendCode(person.mobile)) return;
      throw const HelpException(HelpTrouble.service);
    }
    final id = answer.body['userId'];
    if (answer.status != 200 || id == null) {
      throw const HelpException(HelpTrouble.service);
    }
    _joining[person.mobile] = '$id';
  }

  @override
  Future<Person> enter({required String mobile, required String code}) async {
    final joining = _joining[mobile];
    final answer = joining == null
        ? await _post('/auth/login/verify-otp', {
            'mobile': '+91$mobile',
            'otp': code,
          })
        : await _post('/auth/verify-otp', {
            'userId': joining,
            'mobile': '+91$mobile',
            'otp': code,
          });
    switch (answer.status) {
      case 200:
        break;
      case 400 || 401:
        throw const HelpException(HelpTrouble.wrongCode);
      case 403:
        throw const HelpException(HelpTrouble.blocked);
      default:
        throw const HelpException(HelpTrouble.service);
    }
    final token = answer.body['token'], user = answer.body['user'];
    if (token is! String || user is! Map) {
      throw const HelpException(HelpTrouble.service);
    }
    // A lawyer or a company signing in here would book as themself.
    if (user['role'] != 'citizen') {
      throw const HelpException(HelpTrouble.otherAccount);
    }
    _joining.remove(mobile);
    _session = token;
    await _vault.write(_key, token);
    final first = '${user['firstName'] ?? ''}'.trim();
    return first.isEmpty
        ? Person(mobile: mobile, first: '${user['username'] ?? ''}', last: '')
        : Person(
            mobile: mobile,
            first: first,
            last: '${user['lastName'] ?? ''}'.trim(),
          );
  }

  @override
  Future<void> signOut() async {
    _session = null;
    _joining.clear();
    await _vault.delete(_key);
  }

  // Booking.

  @override
  Future<String?> askForVisit(VisitRequest request) async {
    if (!_mayAsk(request.lawyer)) return _others.askForVisit(request);
    final answer = await _signed(
      (token) => http.MultipartRequest('POST', _at('/appointments/book'))
        ..headers['Authorization'] = 'Bearer $token'
        ..fields.addAll(visitFields(request)),
    );
    if (answer.status != 201) throw const HelpException(HelpTrouble.service);
    final visit = answer.body['appointment'];
    return visit is Map ? '${visit['_id']}' : null;
  }

  @override
  Future<VisitState?> visitState(String id) async {
    final answer = await _signed(
      (token) =>
          http.Request('GET', _at('/appointments/my-requests/$id'))
            ..headers['Authorization'] = 'Bearer $token',
    );
    return answer.status == 200
        ? VisitState.values.asNameMap()['${answer.body['status']}']
        : null;
  }

  // Not connected yet.

  @override
  Future<String> writeNotice(
    Suggestion about, {
    required String said,
    required Person by,
  }) => _others.writeNotice(about, said: said, by: by);

  @override
  Future<Opinion> explain(Suggestion about) => _others.explain(about);

  @override
  Future<CourtCase> findCase(String cnr, {required bool malayalam}) =>
      _others.findCase(cnr, malayalam: malayalam);

  // Talking to the server.

  Uri _at(String path) => Uri.parse('$_server$path');

  Future<_Answer> _post(String path, Map<String, String> body) => _send(
    http.Request('POST', _at(path))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(body),
  );

  /// Sends a request that needs a sign-in. When the sign-in has run out, which
  /// it does after a week, it is dropped so the app can ask again.
  Future<_Answer> _signed(http.BaseRequest Function(String token) make) async {
    final token = _session ??= await _vault.read(_key);
    if (token == null) throw const HelpException(HelpTrouble.signedOut);
    final answer = await _send(make(token));
    if (answer.status == 401) {
      await signOut();
      throw const HelpException(HelpTrouble.signedOut);
    }
    return answer;
  }

  Future<_Answer> _send(http.BaseRequest request) async {
    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(_wait),
      ).timeout(_wait);
    } on TimeoutException {
      throw const HelpException(HelpTrouble.service);
    } catch (_) {
      throw const HelpException(HelpTrouble.offline);
    }
    Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      // An error page. The status says enough.
    }
    return (
      status: response.statusCode,
      body: body is Map<String, dynamic> ? body : const <String, dynamic>{},
    );
  }
}

typedef _Answer = ({int status, Map<String, dynamic> body});

/// What Lejit's booking expects, in the forms its website sends.
Map<String, String> visitFields(VisitRequest r) {
  String two(int n) => '$n'.padLeft(2, '0');
  final day = r.when, hour = day.hour % 12 == 0 ? 12 : day.hour % 12;
  return {
    'lawyerId': r.lawyer.account,
    'fullName': r.by.name,
    'age': '${r.age}',
    'gender': switch (r.gender) {
      Gender.woman => 'Female',
      Gender.man => 'Male',
      Gender.other => 'Other',
    },
    'caseNotes': r.note,
    'selectedDate': '${day.year}-${two(day.month)}-${two(day.day)}',
    'selectedTime':
        '${two(hour)}:${two(day.minute)} ${day.hour < 12 ? 'AM' : 'PM'}',
    'timezone': 'Asia/Kolkata',
    'mobile': '+91${r.by.mobile}',
  };
}

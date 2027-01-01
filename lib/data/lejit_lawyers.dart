import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'lawyers.dart';
import 'mediator.dart';

/// Lejit's public list of lawyers, the one its website shows to guests.
///
/// It only ever reads. Nothing about the person or their dispute is sent: just
/// a pincode and, for the first request, the kind of lawyer.
class LejitLawyers implements LawyerFinder {
  LejitLawyers({this.server = live, http.Client? client})
    : _client = client ?? http.Client();

  /// Change with `--dart-define=LEJIT_API=https://…/v2/backend/api`.
  static const live = String.fromEnvironment(
    'LEJIT_API',
    defaultValue: 'https://api.lejit.ai/v2/backend/api',
  );
  final String server;

  static const _wait = Duration(seconds: 25);
  static const _aPage = 12;

  final http.Client _client;

  /// Kept while the app is open, so going back and forth asks Lejit once.
  final _seen = <String, LawyerList>{};

  @override
  Future<LawyerList> around(Place place, Kind kind) async {
    final key = '${place.pincode} ${kind.name}';
    final seen = _seen[key];
    if (seen != null) return seen;
    // Asked for at the same time. Without it the list is still useful.
    final fitting = _get({
      'pincode': place.pincode,
      'specialization': areasFor(kind).join(','),
      'sortBy': 'distance',
      'sortOrder': 'asc',
      'limit': '8',
    }).then<Map<String, dynamic>?>((a) => a, onError: (_) => null);
    final nearby = await _others(place, 1);
    final list = readList(fitting: await fitting, nearby: nearby);
    return _seen[key] = list;
  }

  @override
  Future<({List<Lawyer> lawyers, bool hasMore})> more(
    Place place,
    int page,
  ) async {
    final answer = await _others(place, page + 1);
    return (lawyers: readLawyers(answer), hasMore: _hasMore(answer));
  }

  Future<Map<String, dynamic>> _others(Place place, int page) => _get({
    'pincode': place.pincode,
    'sortBy': 'lawFirmDetails.yearsOfExperience',
    'sortOrder': 'desc',
    'page': '$page',
    'limit': '$_aPage',
  });

  Future<Map<String, dynamic>> _get(Map<String, String> query) async {
    final http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse(
              '$server/law-firm/get-all-law-firms',
            ).replace(queryParameters: query),
          )
          .timeout(_wait);
    } on TimeoutException {
      throw const LawyerException(LawyerTrouble.service);
    } catch (_) {
      throw const LawyerException(LawyerTrouble.offline);
    }
    if (response.statusCode != 200) {
      throw const LawyerException(LawyerTrouble.service);
    }
    try {
      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } catch (_) {
      throw const LawyerException(LawyerTrouble.service);
    }
  }
}

/// The practice areas that suit each kind of dispute, as Lejit names them.
List<String> areasFor(Kind kind) => switch (kind) {
  Kind.civil => const ['Civil lawyer', 'Contract lawyer'],
  Kind.family => const ['Family lawyer'],
  Kind.business => const [
    'Corporate lawyer',
    'Contract lawyer',
    'Bankruptcy lawyer',
  ],
  Kind.police => const ['Criminal lawyer', 'Cyber lawyer'],
};

LawyerList readList({
  required Map<String, dynamic>? fitting,
  required Map<String, dynamic> nearby,
}) {
  final near = nearby['near'];
  if (near is Map && near['found'] == false) {
    throw const LawyerException(LawyerTrouble.unknownPincode);
  }
  final fit = fitting == null ? const <Lawyer>[] : readLawyers(fitting);
  final ids = {for (final lawyer in fit) lawyer.id};
  final page = nearby['pagination'];
  return LawyerList(
    handleThis: fit,
    others: [
      for (final lawyer in readLawyers(nearby))
        if (!ids.contains(lawyer.id)) lawyer,
    ],
    total: page is Map ? (page['total'] as num?)?.toInt() ?? 0 : 0,
    withinKm: near is Map ? (near['radiusKm'] as num?)?.toInt() ?? 50 : 50,
    hasMore: _hasMore(nearby),
  );
}

bool _hasMore(Map<String, dynamic> answer) {
  final page = answer['pagination'];
  return page is Map &&
      ((page['page'] as num?) ?? 1) < ((page['pages'] as num?) ?? 0);
}

List<Lawyer> readLawyers(Map<String, dynamic> answer) {
  final data = answer['data'];
  final lawyers = <String, Lawyer>{};
  for (final item in data is List ? data.whereType<Map>() : const <Map>[]) {
    final details = item['lawFirmDetails'];
    final about = details is Map ? details : const {};
    final name = [
      about['lawFirmName'],
      item['createdByUsername'],
    ].map(_name).firstWhere((n) => n.isNotEmpty, orElse: () => '');
    final id = '${item['_id'] ?? ''}';
    if (name.isEmpty || id.isEmpty) continue;
    final years = int.tryParse(_given(about['yearsOfExperience']));
    lawyers[id] = Lawyer(
      id: id,
      name: name,
      account: switch (item['createdBy']) {
        {'_id': final Object account} => '$account',
        _ => '',
      },
      city: _calm(_given(item['listingCity'])),
      areas: {
        for (final value in [
          about['specialization'],
        ].expand((v) => v is List ? v : [v]))
          for (final area in '${value ?? ''}'.split(','))
            if (_given(area).isNotEmpty) _given(area),
      }.toList(),
      years: years != null && years > 0 && years < 75 ? years : null,
    );
  }
  return lawyers.values.toList();
}

/// "" for a detail that is missing or stored as "N/A".
String _given(Object? value) {
  final text = '${value ?? ''}'.replaceAll(RegExp(r'\s+'), ' ').trim();
  return RegExp(r'^n/?a$', caseSensitive: false).hasMatch(text) ? '' : text;
}

/// Some accounts have an email address or a phone number for a name. Those are
/// private, so they are never shown.
String _name(Object? value) {
  final text = _given(value);
  final private =
      text.contains('@') || RegExp(r'\d{5}').hasMatch(text.replaceAll(' ', ''));
  // "name_x_123" is a username, not a name.
  final empty = text.length < 3 || text.contains('_') || text == 'Unknown User';
  return private || empty ? '' : _calm(text);
}

/// "ANITHA M." and "anitha m." are both written "Anitha M."
String _calm(String text) {
  if (text != text.toUpperCase() && text != text.toLowerCase()) return text;
  return text.toLowerCase().replaceAllMapped(
    RegExp(r'(^|[\s.\-(&/])([a-z])'),
    (m) => '${m[1]}${m[2]!.toUpperCase()}',
  );
}

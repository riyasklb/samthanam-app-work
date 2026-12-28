import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'mediator.dart';

/// Lejit's own mediation AI, the one behind "Case Mediation" on the web.
class LejitMediator implements Mediator {
  LejitMediator({http.Client? client}) : _client = client ?? http.Client();

  /// Change with `--dart-define=LEJIT_AI=https://…/api/v2`.
  static const _base = String.fromEnvironment(
    'LEJIT_AI',
    defaultValue: 'https://ai.lejit.ai/api/v2',
  );
  static const _wait = Duration(seconds: 100);

  /// The service has no language setting, so we ask in the text. Lowercase on
  /// purpose: the service hides capitalised words as if they were names.
  static const malayalamNote =
      '\n\nplease write the whole answer in simple, everyday malayalam, the way '
      'people talk at home in kerala, not court malayalam. keep only the four '
      'headings in english. in the proposed settlement, write each point in one '
      'or two short sentences. call each side by who they are, such as neighbour '
      'or house owner, in malayalam. never write party 1 or party 2 in the '
      'settlement, in english or in malayalam letters.';

  final http.Client _client;

  @override
  Future<Suggestion> settle(Dispute dispute) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_base/mediate'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody(dispute)),
          )
          .timeout(_wait);
    } on TimeoutException {
      throw const MediatorException(Trouble.service);
    } on http.ClientException {
      throw const MediatorException(Trouble.offline);
    } catch (_) {
      throw const MediatorException(Trouble.offline);
    }
    if (response.statusCode != 200) {
      throw const MediatorException(Trouble.service);
    }
    try {
      final answer = jsonDecode(utf8.decode(response.bodyBytes));
      return readAnswer(
        answer as Map<String, dynamic>,
        malayalam: dispute.malayalam,
      );
    } on MediatorException {
      rethrow;
    } catch (_) {
      throw const MediatorException(Trouble.service);
    }
  }
}

/// The longest text the service accepts.
const maxStory = 5000;

Map<String, String> requestBody(Dispute d) {
  final note = d.malayalam ? LejitMediator.malayalamNote : '';
  final room = maxStory - note.length;
  final story = d.story.trim();
  return {
    'case_description':
        (story.length > room ? story.substring(0, room) : story) + note,
    'dispute_type': d.kind.service,
    'jurisdiction': d.state,
  };
}

/// Turns the service's answer into plain steps.
Suggestion readAnswer(Map<String, dynamic> answer, {required bool malayalam}) {
  final parts = {
    for (final key in ['summary', 'interests', 'settlement', 'considerations'])
      key: _clean(answer[key]),
  };
  final names = _roles(parts.values.join('\n'));
  String plain(String key) => _sayRoles(parts[key]!, names);

  final steps = _lines(plain('settlement'));
  if (steps.isEmpty) {
    // The service puts everything in the summary when it can't find headings.
    steps.addAll(_lines(plain('summary')));
    parts['summary'] = '';
  }
  if (steps.isEmpty) throw const MediatorException(Trouble.service);

  final references = answer['references'];
  return Suggestion(
    steps: steps,
    summary: _lines(plain('summary')).join('\n'),
    needs: _lines(plain('interests')).join('\n'),
    care: _lines(plain('considerations')).join('\n'),
    cases: [
      if (references is List)
        for (final ref in references.whereType<Map>())
          [
            ref['title'],
            ref['court'],
            ref['publishdate'],
          ].where((part) => '${part ?? ''}'.trim().isNotEmpty).join(', '),
    ].where((line) => line.isNotEmpty).toList(),
    malayalam: malayalam,
  );
}

final _heading = RegExp(
  r'^\s*(?:#{1,4}\s*)?\**\s*(?:summary|party interests|proposed settlement|mediator considerations)\s*:?\s*\**\s*:?[ \t]*(?=\n|$)',
  caseSensitive: false,
);

String _clean(Object? text) =>
    '${text ?? ''}'.trim().replaceFirst(_heading, '').trim();

final _marker = RegExp(r'^\s*(?:#{1,4}\s+|[-*•]\s+|\d{1,2}[.)]\s+)+');

/// One line for each point, without list marks or bold marks.
List<String> _lines(String text) => text
    .split('\n')
    .map(
      (line) => line
          .replaceAll(RegExp(r'\*\*|__|`'), '')
          .replaceFirst(_marker, '')
          .trim(),
    )
    .where((line) => RegExp(r'[^\s:*\-–—]').hasMatch(line))
    .toList();

/// "Party 1 (tenant)" tells us that Party 1 is the tenant.
Map<String, String> _roles(String text) {
  final found = <String, String>{};
  for (final m in RegExp(
    r'Party (\d)\s*\(([^()\n]{2,40})\)',
  ).allMatches(text)) {
    found.putIfAbsent(m[1]!, () => m[2]!.trim());
  }
  // Two people with the same role would become one person.
  final clear = found.values.toSet().length == found.length;
  return clear ? found : const {};
}

/// Says "the tenant" where the service says "Party 1".
String _sayRoles(String text, Map<String, String> roles) {
  roles.forEach((number, role) {
    final english = RegExp(r'^[\x00-\x7F]+$').hasMatch(role);
    final lower = role.isEmpty
        ? role
        : role[0].toLowerCase() + role.substring(1);
    text = text.replaceAllMapped(
      RegExp('Party $number(?:\\s*\\(${RegExp.escape(role)}\\))?(?!\\d)'),
      (m) {
        if (!english) return role;
        final before = text.substring(0, m.start);
        final starts = RegExp(
          r'(?:^|[\n.!?:]\s*|[-*•]\s+)\**$',
        ).hasMatch(before);
        return starts ? 'The $lower' : 'the $lower';
      },
    );
  });
  return text;
}

import 'dart:convert';

/// The four kinds of dispute, with the names the Lejit AI service expects.
enum Kind {
  civil('Civil'),
  family('Family'),
  business('Commercial'),
  police('Criminal');

  const Kind(this.service);
  final String service;
}

/// What the person told us.
class Dispute {
  const Dispute({
    required this.story,
    required this.kind,
    required this.state,
    required this.malayalam,
  });

  final String story;
  final Kind kind;

  /// In English, as the service expects: "Kerala".
  final String state;

  /// The language to answer in.
  final bool malayalam;
}

/// Money that comes back: the part nobody disputes, and the part still open.
typedef Money = ({int sure, int open});

/// A way to settle the dispute.
class Suggestion {
  const Suggestion({
    required this.steps,
    this.summary = '',
    this.needs = '',
    this.care = '',
    this.cases = const [],
    this.money,
    this.isExample = false,
    this.malayalam = true,
    this.kind = Kind.civil,
    this.state = 'Kerala',
  });

  final List<String> steps;
  final String summary, needs, care;

  /// Court decisions the AI looked at.
  final List<String> cases;
  final Money? money;

  /// The built-in example, which never went to the AI.
  final bool isExample;

  /// The language that was asked for.
  final bool malayalam;

  /// What it was about, to find the right kind of lawyer later.
  final Kind kind;
  final String state;

  /// Tells one suggestion from another, for what is made from it later.
  String get id => '${steps.join().length} ${steps.first}';

  Suggestion about(Dispute dispute) => Suggestion(
    steps: steps,
    summary: summary,
    needs: needs,
    care: care,
    cases: cases,
    money: money,
    isExample: isExample,
    malayalam: malayalam,
    kind: dispute.kind,
    state: dispute.state,
  );

  /// Malayalam was asked for and the AI answered in another language.
  bool get inWrongLanguage =>
      malayalam && !RegExp('[\u0D00-\u0D7F]').hasMatch(steps.join());

  String encode() => jsonEncode({
    'steps': steps,
    'summary': summary,
    'needs': needs,
    'care': care,
    'cases': cases,
    'sure': money?.sure,
    'open': money?.open,
    'example': isExample,
    'ml': malayalam,
    'kind': kind.name,
    'state': state,
  });

  /// Null when nothing was saved, or it can't be read.
  static Suggestion? decode(String? saved) {
    if (saved == null) return null;
    try {
      final m = jsonDecode(saved) as Map<String, dynamic>;
      final sure = m['sure'] as int?, open = m['open'] as int?;
      return Suggestion(
        steps: (m['steps'] as List).cast<String>().toList(),
        summary: m['summary'] as String,
        needs: m['needs'] as String,
        care: m['care'] as String,
        cases: (m['cases'] as List).cast<String>().toList(),
        money: sure == null || open == null ? null : (sure: sure, open: open),
        isExample: m['example'] as bool,
        malayalam: m['ml'] as bool,
        // Not there in suggestions saved by the first version.
        kind: Kind.values.asNameMap()[m['kind']] ?? Kind.civil,
        state: m['state'] as String? ?? 'Kerala',
      );
    } catch (_) {
      return null;
    }
  }
}

/// Why there is no suggestion.
enum Trouble { offline, service }

class MediatorException implements Exception {
  const MediatorException(this.trouble);
  final Trouble trouble;
}

/// The AI. It never takes a side and is never a person.
abstract interface class Mediator {
  /// Throws [MediatorException] when it can't answer.
  Future<Suggestion> settle(Dispute dispute);
}

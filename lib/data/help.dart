import 'lawyers.dart';
import 'mediator.dart';

/// The person holding the phone, once they have signed in.
class Person {
  const Person({required this.mobile, required this.first, required this.last});

  /// Ten digits, without +91.
  final String mobile;
  final String first, last;
  String get name => '$first $last'.trim();

  Map<String, Object?> toJson() => {
    'mobile': mobile,
    'first': first,
    'last': last,
  };

  static Person? fromJson(Object? m) => m is Map
      ? Person(
          mobile: '${m['mobile']}',
          first: '${m['first']}',
          last: '${m['last']}',
        )
      : null;
}

enum Gender { woman, man, other }

/// What the lawyer has answered. The names are the ones Lejit uses.
enum VisitState { pending, accepted, declined, cancelled }

/// A meeting with a lawyer that the person has asked for.
class Visit {
  const Visit({
    required this.lawyer,
    required this.city,
    required this.when,
    this.id,
    this.state = VisitState.pending,
  });

  final String lawyer, city;
  final DateTime when;

  /// Null for a made-up one.
  final String? id;
  final VisitState state;

  Visit answered(VisitState state) =>
      Visit(lawyer: lawyer, city: city, when: when, id: id, state: state);

  Map<String, Object?> toJson() => {
    'lawyer': lawyer,
    'city': city,
    'when': when.toIso8601String(),
    'id': id,
    'state': state.name,
  };

  static Visit? fromJson(Object? m) {
    if (m is! Map) return null;
    final when = DateTime.tryParse('${m['when']}');
    return when == null
        ? null
        : Visit(
            lawyer: '${m['lawyer']}',
            city: '${m['city']}',
            when: when,
            id: m['id'] as String?,
            state:
                VisitState.values.asNameMap()['${m['state']}'] ??
                VisitState.pending,
          );
  }
}

/// What the law says about a dispute: the short answer first.
class Opinion {
  const Opinion({
    required this.answer,
    required this.steps,
    this.laws = const [],
    this.judgments = const [],
  });

  final String answer;
  final List<String> steps, laws, judgments;
}

/// How far a court case has come.
enum CourtStage { filed, noticeSent, hearing, decided }

class CourtCase {
  const CourtCase({
    required this.cnr,
    required this.court,
    required this.stage,
    this.next,
    this.orders = const [],
  });

  final String cnr, court;
  final CourtStage stage;

  /// The next hearing. Null when none is listed.
  final DateTime? next;

  /// The days on which the court wrote an order.
  final List<DateTime> orders;

  Map<String, Object?> toJson() => {
    'cnr': cnr,
    'court': court,
    'stage': stage.name,
    'next': next?.toIso8601String(),
    'orders': [for (final day in orders) day.toIso8601String()],
  };

  static CourtCase? fromJson(Object? m) {
    if (m is! Map) return null;
    return CourtCase(
      cnr: '${m['cnr']}',
      court: '${m['court']}',
      stage: CourtStage.values.asNameMap()['${m['stage']}'] ?? CourtStage.filed,
      next: DateTime.tryParse('${m['next']}'),
      orders: [
        for (final day in m['orders'] is List ? m['orders'] as List : const [])
          ?DateTime.tryParse('$day'),
      ],
    );
  }
}

/// A case's number: 16 letters and digits, printed on the court papers.
String cleanCnr(String text) =>
    text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

/// Everything needed to ask a lawyer for a meeting.
class VisitRequest {
  const VisitRequest({
    required this.lawyer,
    required this.when,
    required this.note,
    required this.age,
    required this.gender,
    required this.by,
  });

  final Lawyer lawyer;
  final DateTime when;
  final String note;
  final int age;
  final Gender gender;
  final Person by;
}

enum HelpTrouble {
  offline,
  service,
  wrongCode,
  noSuchCase,

  /// The sign-in has run out.
  signedOut,

  /// The number belongs to a lawyer or a company on Lejit.
  otherAccount,

  /// Lejit has closed this account.
  blocked,
}

/// The kinds of help, which are connected one at a time.
enum Part { signIn, visit, notice, opinion, court }

class HelpException implements Exception {
  const HelpException(this.trouble);
  final HelpTrouble trouble;
}

/// The help that needs a sign-in. The screens only know this, so the samples
/// can be swapped for Lejit's real services without touching them.
abstract interface class LegalHelp {
  /// True while the answers are made up. The screens then say so.
  bool isSample(Part part, {Lawyer? lawyer});

  /// Sends a code by SMS. False when nobody has this number yet: then ask for
  /// a name and [join].
  Future<bool> sendCode(String mobile);

  /// Makes an account and sends the code.
  Future<void> join(Person person);

  Future<Person> enter({required String mobile, required String code});

  Future<void> signOut();

  /// A letter to the other person, ready to read and change.
  ///
  /// [said] is the dispute in the person's own words.
  Future<String> writeNotice(
    Suggestion about, {
    required String said,
    required Person by,
  });

  Future<Opinion> explain(Suggestion about);

  Future<CourtCase> findCase(String cnr, {required bool malayalam});

  /// The request's id, to ask about it later. Null for a made-up one.
  Future<String?> askForVisit(VisitRequest request);

  /// What the lawyer has answered. Null when that can't be told now.
  Future<VisitState?> visitState(String id);
}

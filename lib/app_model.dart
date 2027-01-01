import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/help.dart';
import 'data/lawyers.dart';
import 'data/listener.dart';
import 'data/mediator.dart';
import 'words.dart';

/// What the whole app shares: the language, and the last suggestion.
class AppModel extends ChangeNotifier {
  AppModel._(this._prefs, this.mediator, this.listener, this.lawyers, this.help)
    : _words = Words(ml: _prefs.getString(_langKey) != 'en'),
      _last = Suggestion.decode(_prefs.getString(_lastKey)),
      _place = Place.decode(_prefs.getString(_placeKey)),
      mine = Mine._decode(_prefs.getString(_mineKey));

  static Future<AppModel> load({
    required Mediator mediator,
    required VoiceListener listener,
    required LawyerFinder lawyers,
    LegalHelp? help,
  }) async => AppModel._(
    await SharedPreferences.getInstance(),
    mediator,
    listener,
    lawyers,
    help,
  );

  static const _langKey = 'language',
      _lastKey = 'last_suggestion',
      _placeKey = 'place',
      _mineKey = 'mine';

  final SharedPreferences _prefs;
  final Mediator mediator;
  final VoiceListener listener;
  final LawyerFinder lawyers;

  /// Null hides everything that needs a sign-in.
  final LegalHelp? help;

  /// What the person has made or asked for. Change it with [change].
  final Mine mine;

  void change(void Function(Mine mine) edit) {
    edit(mine);
    _prefs.setString(_mineKey, mine._encode());
    notifyListeners();
  }

  /// Leaves nothing of the person on this phone, except the language.
  void forgetEverything() {
    mine._clear();
    _last = null;
    _place = null;
    for (final key in [_mineKey, _lastKey, _placeKey]) {
      _prefs.remove(key);
    }
    notifyListeners();
  }

  /// Malayalam until the person chooses English.
  Words get words => _words;
  Words _words;

  /// Kept only on this phone, and only the latest one.
  Suggestion? get last => _last;
  Suggestion? _last;

  /// Where to look for a lawyer. Asked once, then remembered on this phone.
  Place? get place => _place;
  Place? _place;

  void lookIn(Place place) {
    _place = place;
    _prefs.setString(_placeKey, place.encode());
    notifyListeners();
  }

  void useMalayalam(bool ml) {
    if (ml == _words.ml) return;
    _words = Words(ml: ml);
    _prefs.setString(_langKey, _words.code);
    notifyListeners();
  }

  void keep(Suggestion suggestion) {
    _last = suggestion;
    _prefs.setString(_lastKey, suggestion.encode());
    notifyListeners();
  }

  void forget() {
    _last = null;
    _prefs.remove(_lastKey);
    notifyListeners();
  }
}

/// What the person has made or asked for. Kept only on this phone.
class Mine {
  Mine._();

  Person? person;

  /// Asked once, when they first book a lawyer.
  int? age;
  Gender? gender;
  Visit? visit;

  /// The notice as they last left it, and the suggestion it came from.
  String? notice, noticeFor;
  CourtCase? court;
  bool remind = true;

  bool get isEmpty =>
      person == null && visit == null && notice == null && court == null;

  void _clear() {
    person = null;
    age = null;
    gender = null;
    visit = null;
    notice = null;
    noticeFor = null;
    court = null;
    remind = true;
  }

  String _encode() => jsonEncode({
    'person': person?.toJson(),
    'age': age,
    'gender': gender?.name,
    'visit': visit?.toJson(),
    'notice': notice,
    'noticeFor': noticeFor,
    'court': court?.toJson(),
    'remind': remind,
  });

  static Mine _decode(String? saved) {
    final mine = Mine._();
    if (saved == null) return mine;
    try {
      final m = jsonDecode(saved) as Map<String, dynamic>;
      return mine
        ..person = Person.fromJson(m['person'])
        ..age = m['age'] as int?
        ..gender = Gender.values.asNameMap()[m['gender']]
        ..visit = Visit.fromJson(m['visit'])
        ..notice = m['notice'] as String?
        ..noticeFor = m['noticeFor'] as String?
        ..court = CourtCase.fromJson(m['court'])
        ..remind = m['remind'] as bool? ?? true;
    } catch (_) {
      return Mine._();
    }
  }
}

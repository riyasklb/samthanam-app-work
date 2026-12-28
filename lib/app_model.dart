import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/listener.dart';
import 'data/mediator.dart';
import 'words.dart';

/// What the whole app shares: the language, and the last suggestion.
class AppModel extends ChangeNotifier {
  AppModel._(this._prefs, this.mediator, this.listener)
    : _words = Words(ml: _prefs.getString(_langKey) != 'en'),
      _last = Suggestion.decode(_prefs.getString(_lastKey));

  static Future<AppModel> load({
    required Mediator mediator,
    required VoiceListener listener,
  }) async =>
      AppModel._(await SharedPreferences.getInstance(), mediator, listener);

  static const _langKey = 'language', _lastKey = 'last_suggestion';

  final SharedPreferences _prefs;
  final Mediator mediator;
  final VoiceListener listener;

  /// Malayalam until the person chooses English.
  Words get words => _words;
  Words _words;

  /// Kept only on this phone, and only the latest one.
  Suggestion? get last => _last;
  Suggestion? _last;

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

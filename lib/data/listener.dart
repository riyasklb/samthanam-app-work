import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'loudness.dart';

enum VoiceProblem { notAllowed, noLanguage, heardNothing }

/// Turns speech into text.
abstract interface class VoiceListener {
  /// [onWords] gets everything heard so far. [onEnd] is called once.
  /// [onLoudness] gets how loud the voice is, from 0 to 1.
  Future<void> start({
    required bool malayalam,
    required ValueChanged<String> onWords,
    required ValueChanged<VoiceProblem?> onEnd,
    ValueChanged<double>? onLoudness,
  });

  Future<void> stop();
}

/// Uses the phone's own speech recognition.
class PhoneListener implements VoiceListener {
  final _speech = SpeechToText();
  ValueChanged<VoiceProblem?>? _onEnd;
  bool _heard = false;

  void _end([VoiceProblem? problem]) {
    final onEnd = _onEnd;
    _onEnd = null;
    onEnd?.call(problem);
  }

  @override
  Future<void> start({
    required bool malayalam,
    required ValueChanged<String> onWords,
    required ValueChanged<VoiceProblem?> onEnd,
    ValueChanged<double>? onLoudness,
  }) async {
    _onEnd = onEnd;
    _heard = false;
    final loudness = Loudness();
    try {
      final ready = await _speech.initialize(
        onStatus: (status) {
          if (status == SpeechToText.doneStatus) {
            _end(_heard ? null : VoiceProblem.heardNothing);
          }
        },
        onError: (error) {
          final message = error.errorMsg;
          if (_heard) return _end();
          _end(
            message.contains('language')
                ? VoiceProblem.noLanguage
                : RegExp('permission|authorized|disabled').hasMatch(message)
                ? VoiceProblem.notAllowed
                : VoiceProblem.heardNothing,
          );
        },
      );
      if (!ready) return _end(VoiceProblem.notAllowed);
      final code = malayalam ? 'ml' : 'en';
      // iPhones quietly listen in another language when one is missing.
      // Android's list is often incomplete, so there we just try.
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final known = await _speech.locales();
        if (!known.any((l) => l.localeId.startsWith(code))) {
          return _end(VoiceProblem.noLanguage);
        }
      }
      // They may have tapped Done while the phone was asking for permission.
      if (_onEnd == null) return;
      await _speech.listen(
        onResult: (result) {
          if (result.recognizedWords.isEmpty) return;
          _heard = true;
          onWords(result.recognizedWords);
        },
        onSoundLevelChange: (level) => onLoudness?.call(loudness(level)),
        listenOptions: SpeechListenOptions(
          localeId: '${code}_IN',
          listenMode: ListenMode.dictation,
          listenFor: const Duration(minutes: 3),
          pauseFor: const Duration(seconds: 6),
          cancelOnError: true,
        ),
      );
    } catch (_) {
      _end(VoiceProblem.notAllowed);
    }
  }

  @override
  Future<void> stop() async {
    _end();
    await _speech.stop();
  }
}

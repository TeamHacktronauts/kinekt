import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  DateTime _lastCueTime = DateTime.fromMillisecondsSinceEpoch(0);
  String _lastSpokenCue = '';

  Future<void> init(String language) async {
    try {
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      await setLanguage(language);
    } catch (_) {}
  }

  Future<void> setLanguage(String language) async {
    try {
      if (language == 'hi') {
        await _flutterTts.setLanguage('hi-IN');
      } else if (language == 'bn') {
        await _flutterTts.setLanguage('bn-IN');
      } else {
        await _flutterTts.setLanguage('en-IN');
      }
    } catch (_) {}
  }

  /// Speaks instant reflexive form cue throttled to prevent voice clutter.
  Future<void> speakReflexCue(String cue, {bool force = false}) async {
    final now = DateTime.now();
    if (!force && cue == _lastSpokenCue && now.difference(_lastCueTime).inMilliseconds < 3000) {
      return;
    }
    if (!force && now.difference(_lastCueTime).inMilliseconds < 2200) {
      return;
    }

    _lastCueTime = now;
    _lastSpokenCue = cue;
    try {
      await _flutterTts.stop();
      await _flutterTts.speak(cue);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (_) {}
  }
}

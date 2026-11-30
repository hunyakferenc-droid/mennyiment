import 'menti_speech_native.dart'
    if (dart.library.js_interop) 'menti_speech_web.dart'
    as platform;

/// A future provider can implement this without receiving chat history.
abstract interface class MentiSpeech {
  Future<bool> say(String text, String language, double volume);
  Future<void> stop();
}

class PlatformMentiSpeech implements MentiSpeech {
  const PlatformMentiSpeech();
  @override
  Future<bool> say(String text, String language, double volume) =>
      platform.speakLocally(text, language, volume);

  @override
  Future<void> stop() => platform.stopSpeech();
}

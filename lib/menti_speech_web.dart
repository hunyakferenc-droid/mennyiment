import 'dart:js_interop';

@JS('speechSynthesis')
external _Speech? get _speech;

extension type _Speech(JSObject _) implements JSObject {
  external JSArray<_Voice> getVoices();
  external void speak(_Utterance value);
  external void cancel();
}

extension type _Voice(JSObject _) implements JSObject {
  external String get lang;
  external bool get localService;
}

@JS('SpeechSynthesisUtterance')
extension type _Utterance._(JSObject _) implements JSObject {
  external factory _Utterance(String text);
  external set lang(String value);
  external set voice(_Voice value);
  external set volume(double value);
}

Future<bool> speakLocally(String text, String language, double volume) async {
  final speech = _speech;
  if (speech == null) return false;
  final voices = speech.getVoices().toDart;
  final voice = voices
      .where(
        (voice) =>
            voice.localService &&
            voice.lang.toLowerCase().split(RegExp('[-_]')).first == language,
      )
      .firstOrNull;
  if (voice == null) return false;
  speech.cancel();
  speech.speak(
    _Utterance(text)
      ..lang = voice.lang
      ..voice = voice
      ..volume = volume,
  );
  return true;
}

Future<void> stopSpeech() async => _speech?.cancel();

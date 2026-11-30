import 'package:flutter/services.dart';

const _channel = MethodChannel('mennyiment/life_speech');

Future<bool> speakLocally(String text, String language, double volume) async {
  try {
    return await _channel.invokeMethod<bool>('speak', {
          'text': text,
          'language': language,
          'volume': volume,
        }) ??
        false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}

Future<void> stopSpeech() async {
  try {
    await _channel.invokeMethod<void>('stop');
  } on PlatformException {
    return;
  } on MissingPluginException {
    return;
  }
}

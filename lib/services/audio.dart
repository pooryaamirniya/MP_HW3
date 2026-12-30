import 'package:flutter/services.dart';

class GameAudio {
  static const _channel = MethodChannel('sharif_rush/audio');

  Future<void> send(String event) async {
    try {
      await _channel.invokeMethod<void>(event);
    } on MissingPluginException {
      // Flutter widget tests run without the Android engine.
    } on PlatformException {
      // A missing audio device must not interrupt a run.
    }
  }
}

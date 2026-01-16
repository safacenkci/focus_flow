import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _effectPlayer = AudioPlayer(); // For alarms
  final AudioPlayer _ambientPlayer = AudioPlayer(); // For looping background sounds

  bool _isSoundEnabled = true;

  void setSoundEnabled(bool enabled) {
    _isSoundEnabled = enabled;
    if (!enabled) {
      stopAmbient();
      _effectPlayer.stop();
    }
  }

  Future<void> playAlarm() async {
    if (!_isSoundEnabled) return;
    try {
      // Ensure you have 'assets/sounds/alarm.mp3'
      await _effectPlayer.setReleaseMode(ReleaseMode.release);
      await _effectPlayer.play(AssetSource('sounds/alarm.mp3'), mode: PlayerMode.lowLatency);
    } catch (e) {
      // Handle asset not found
    }
  }

  Future<void> playAmbient(String soundFileName) async {
    if (!_isSoundEnabled) return;
    try {
      await _ambientPlayer.setReleaseMode(ReleaseMode.loop);
      // Ensure you have files like 'assets/sounds/rain.mp3'
      await _ambientPlayer.play(AssetSource('sounds/$soundFileName'));
    } catch (e) {
      // Handle asset not found
    }
  }

  Future<void> stopAmbient() async {
    await _ambientPlayer.stop();
  }

  Future<void> stop() async {
    await _effectPlayer.stop();
    await _ambientPlayer.stop();
  }

  Future<void> stopAll() async {
    await _effectPlayer.stop();
    await _ambientPlayer.stop();
  }
}

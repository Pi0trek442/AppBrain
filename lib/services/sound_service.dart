import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  bool soundEnabled = true;

  Future<void> play(String assetName) async {
    if (!soundEnabled) return;
    try {
      final player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.release);
      await player.play(AssetSource('sounds/$assetName'));
    } catch (_) {
      // Ignore audio errors on platforms without audio device
    }
  }
}

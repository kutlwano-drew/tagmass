import 'package:just_audio/just_audio.dart';

class AudioPlaybackService {
  final AudioPlayer _player = AudioPlayer();

  // Expose raw streams to feed standard Flutter StreamBuilders directly
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<Duration> get positionStream => _player.positionStream;

  bool get playing => _player.playing;

  /// Loads a path from disk natively via GStreamer
  Future<void> loadTrack(String filePath) async {
    try {
      await _player.setAudioSource(AudioSource.file(filePath));
    } catch (e) {
      throw Exception("Playback engine failed to resolve file asset: $e");
    }
  }

  Future<void> play() async => await _player.play();
  Future<void> pause() async => await _player.pause();
  Future<void> stop() async => await _player.stop();
  Future<void> seek(Duration position) async => await _player.seek(position);

  /// Always call this when closing down the parent workbench or app context
  Future<void> dispose() async {
    await _player.dispose();
  }
}
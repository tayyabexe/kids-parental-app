import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/ui/material.dart';
import 'package:video_player/video_player.dart';

/// Thin seam over the video engine so the player screen can be tested and
/// screenshotted without a platform player. The real engine is
/// `video_player` (ExoPlayer on Android) playing a local file only.
abstract class KidsPlayerEngine implements Listenable {
  Future<void> initialize();
  Duration get position;
  Duration get duration;
  bool get isPlaying;
  bool get isInitialized;
  bool get hasError;
  double get aspectRatio;
  Future<void> play();
  Future<void> pause();
  Future<void> seekTo(Duration position);
  Widget buildView();
  Future<void> dispose();
}

class VideoPlayerEngine implements KidsPlayerEngine {
  VideoPlayerEngine(String path)
    : _c = VideoPlayerController.file(
        File(path),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
      );

  final VideoPlayerController _c;

  @override
  Future<void> initialize() => _c.initialize();
  @override
  Duration get position => _c.value.position;
  @override
  Duration get duration => _c.value.duration;
  @override
  bool get isPlaying => _c.value.isPlaying;
  @override
  bool get isInitialized => _c.value.isInitialized;
  @override
  bool get hasError => _c.value.hasError;
  @override
  double get aspectRatio =>
      _c.value.isInitialized ? _c.value.aspectRatio : 16 / 9;
  @override
  Future<void> play() => _c.play();
  @override
  Future<void> pause() => _c.pause();
  @override
  Future<void> seekTo(Duration position) => _c.seekTo(position);
  @override
  Widget buildView() => VideoPlayer(_c);
  @override
  Future<void> dispose() => _c.dispose();
  @override
  void addListener(VoidCallback listener) => _c.addListener(listener);
  @override
  void removeListener(VoidCallback listener) => _c.removeListener(listener);
}

/// Creates the engine for a local file path. Overridden in tests.
final playerEngineFactoryProvider =
    Provider<KidsPlayerEngine Function(String path)>(
      (ref) => VideoPlayerEngine.new,
    );

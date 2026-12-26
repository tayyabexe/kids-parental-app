import 'dart:async';

import '../../native/native_bridge.dart';
import '../models/kiosk.dart';

/// Scriptable [NativeBridge] for tests. Set the public fields to simulate
/// the device (elapsed realtime, boot count, volume, capabilities).
class FakeNativeBridge implements NativeBridge {
  FakeNativeBridge({
    this.elapsedMs = 1000000,
    this.boot = 1,
    this.volume = 0.6,
    this.caps = const KioskCapabilities(sdkInt: 35, manufacturer: 'infinix'),
    this.space = const StorageSpace(
        freeBytes: 24 * 1024 * 1024 * 1024, totalBytes: 64 * 1024 * 1024 * 1024),
  });

  int? elapsedMs;
  int? boot;
  double volume;
  int? ceiling;
  bool kidsMode = false;
  bool lockTask = false;
  bool audioFocusGranted = true;
  KioskCapabilities caps;
  StorageSpace? space;
  int? durationMs = 5 * 60 * 1000;
  bool thumbnailOk = true;
  final List<String> calls = [];
  final StreamController<NativeEvent> _events =
      StreamController<NativeEvent>.broadcast();

  /// Pushes an event as if Kotlin sent it.
  void emit(NativeEvent e) => _events.add(e);

  @override
  Stream<NativeEvent> get events => _events.stream;

  @override
  Future<double> getMediaVolume() async => volume;

  @override
  Future<void> setMediaVolume(double fraction) async {
    calls.add('setMediaVolume');
    var v = fraction.clamp(0.0, 1.0);
    if (ceiling != null && v > ceiling! / 100) v = ceiling! / 100;
    volume = v;
    _events.add(VolumeChangedEvent(volume));
  }

  @override
  Future<void> setVolumeCeiling(int? percent) async {
    calls.add('setVolumeCeiling:$percent');
    ceiling = percent;
    if (percent != null && volume > percent / 100) {
      volume = percent / 100;
      _events.add(VolumeChangedEvent(volume));
    }
  }

  @override
  Future<int?> elapsedRealtimeMs() async => elapsedMs;

  @override
  Future<int?> bootCount() async => boot;

  @override
  Future<void> enterKidsMode({bool keepScreenOn = true}) async {
    calls.add('enterKidsMode');
    kidsMode = true;
  }

  @override
  Future<void> exitKidsMode() async {
    calls.add('exitKidsMode');
    kidsMode = false;
  }

  @override
  Future<KioskCapabilities> getKioskCapabilities() async => caps;

  @override
  Future<bool> startLockTask() async {
    calls.add('startLockTask');
    lockTask = caps.canLockTask;
    return lockTask;
  }

  @override
  Future<void> stopLockTask() async {
    calls.add('stopLockTask');
    lockTask = false;
  }

  @override
  Future<bool> requestAudioFocus() async {
    calls.add('requestAudioFocus');
    return audioFocusGranted;
  }

  @override
  Future<void> abandonAudioFocus() async => calls.add('abandonAudioFocus');

  @override
  Future<bool> openBatterySettings() async {
    calls.add('openBatterySettings');
    return true;
  }

  @override
  Future<StorageSpace?> getStorageSpace(String path) async => space;

  @override
  Future<bool> generateThumbnail(String videoPath, String outPath,
      {double atFraction = 0.1, int maxWidth = 640}) async {
    calls.add('generateThumbnail:$atFraction');
    return thumbnailOk;
  }

  @override
  Future<int?> getVideoDurationMs(String videoPath) async => durationMs;
}

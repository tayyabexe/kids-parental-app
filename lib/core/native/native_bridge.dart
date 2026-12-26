import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../services/models/kiosk.dart';

/// Events pushed from Kotlin on the `com.kidscartoon.hub/events` channel.
@immutable
sealed class NativeEvent {
  const NativeEvent();

  static NativeEvent? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final type = raw['type'];
    switch (type) {
      case 'volume':
        return VolumeChangedEvent((raw['fraction'] as num?)?.toDouble() ?? 0);
      case 'audioFocus':
        final change = switch (raw['change']) {
          'gain' => AudioFocusChange.gain,
          'loss' => AudioFocusChange.loss,
          'lossTransient' => AudioFocusChange.lossTransient,
          'lossTransientCanDuck' => AudioFocusChange.lossTransientCanDuck,
          _ => null,
        };
        return change == null ? null : AudioFocusEvent(change);
      case 'windowFocus':
        return WindowFocusEvent(raw['hasFocus'] == true);
      case 'backPressed':
        return const BackPressedEvent();
      case 'lockTask':
        return LockTaskEvent(raw['active'] == true);
    }
    return null;
  }
}

class VolumeChangedEvent extends NativeEvent {
  const VolumeChangedEvent(this.fraction);

  /// 0..1 of the device's media volume maximum.
  final double fraction;
}

class AudioFocusEvent extends NativeEvent {
  const AudioFocusEvent(this.change);
  final AudioFocusChange change;
}

class WindowFocusEvent extends NativeEvent {
  const WindowFocusEvent(this.hasFocus);
  final bool hasFocus;
}

class BackPressedEvent extends NativeEvent {
  const BackPressedEvent();
}

class LockTaskEvent extends NativeEvent {
  const LockTaskEvent(this.active);
  final bool active;
}

/// Thin typed wrapper around the Kotlin side (MainActivity + helpers).
///
/// Every method is safe to call on any platform: when the channel is missing
/// (tests, desktop) methods return neutral fallbacks instead of throwing.
abstract interface class NativeBridge {
  Future<double> getMediaVolume();
  Future<void> setMediaVolume(double fraction);

  /// Ceiling in percent (0..100) or null to remove it. While set, Kotlin
  /// clamps STREAM_MUSIC on every change and intercepts volume keys.
  Future<void> setVolumeCeiling(int? percent);

  /// `SystemClock.elapsedRealtime()` in ms, or null when unavailable.
  Future<int?> elapsedRealtimeMs();

  /// `Settings.Global.BOOT_COUNT`, or null when unavailable.
  Future<int?> bootCount();

  /// Immersive sticky full screen, re-applied on focus change.
  Future<void> enterKidsMode({bool keepScreenOn = true});
  Future<void> exitKidsMode();

  Future<KioskCapabilities> getKioskCapabilities();

  /// Returns true if lock task actually started.
  Future<bool> startLockTask();
  Future<void> stopLockTask();

  Future<bool> requestAudioFocus();
  Future<void> abandonAudioFocus();

  /// Opens the system battery-optimisation list (fallback: app details) so
  /// the parent can exempt the app on Infinix / Tecno (REST-03).
  Future<bool> openBatterySettings();

  /// Space on the volume holding [path].
  Future<StorageSpace?> getStorageSpace(String path);

  /// Writes a JPEG frame of [videoPath] at [atFraction] of its duration to
  /// [outPath]. Returns false on failure.
  Future<bool> generateThumbnail(
    String videoPath,
    String outPath, {
    double atFraction = 0.1,
    int maxWidth = 640,
  });

  /// Duration in ms read with MediaMetadataRetriever, or null.
  Future<int?> getVideoDurationMs(String videoPath);

  /// Broadcast stream of native events.
  Stream<NativeEvent> get events;
}

/// MethodChannel implementation used on Android.
class MethodChannelNativeBridge implements NativeBridge {
  MethodChannelNativeBridge({
    MethodChannel? method,
    EventChannel? events,
  })  : _method = method ?? const MethodChannel(methodChannelName),
        _eventsChannel = events ?? const EventChannel(eventChannelName);

  static const String methodChannelName = 'com.kidscartoon.hub/native';
  static const String eventChannelName = 'com.kidscartoon.hub/events';

  final MethodChannel _method;
  final EventChannel _eventsChannel;
  Stream<NativeEvent>? _events;

  Future<T?> _invoke<T>(String method, [Object? args]) async {
    try {
      return await _method.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('NativeBridge.$method failed: ${e.code} ${e.message}');
      return null;
    }
  }

  @override
  Future<double> getMediaVolume() async =>
      (await _invoke<num>('getMediaVolume'))?.toDouble() ?? 1.0;

  @override
  Future<void> setMediaVolume(double fraction) =>
      _invoke<void>('setMediaVolume', {'fraction': fraction.clamp(0.0, 1.0)});

  @override
  Future<void> setVolumeCeiling(int? percent) => _invoke<void>(
      'setVolumeCeiling', {'percent': percent?.clamp(0, 100)});

  @override
  Future<int?> elapsedRealtimeMs() async =>
      (await _invoke<num>('elapsedRealtime'))?.toInt();

  @override
  Future<int?> bootCount() async => (await _invoke<num>('bootCount'))?.toInt();

  @override
  Future<void> enterKidsMode({bool keepScreenOn = true}) =>
      _invoke<void>('enterKidsMode', {'keepScreenOn': keepScreenOn});

  @override
  Future<void> exitKidsMode() => _invoke<void>('exitKidsMode');

  @override
  Future<KioskCapabilities> getKioskCapabilities() async {
    final map = await _invoke<Map>('getKioskCapabilities');
    if (map == null) return const KioskCapabilities();
    return KioskCapabilities(
      isDeviceOwner: map['isDeviceOwner'] == true,
      isLockTaskPermitted: map['isLockTaskPermitted'] == true,
      sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 0,
      manufacturer: (map['manufacturer'] as String? ?? '').toLowerCase(),
    );
  }

  @override
  Future<bool> startLockTask() async =>
      (await _invoke<bool>('startLockTask')) ?? false;

  @override
  Future<void> stopLockTask() => _invoke<void>('stopLockTask');

  @override
  Future<bool> requestAudioFocus() async =>
      (await _invoke<bool>('requestAudioFocus')) ?? true;

  @override
  Future<void> abandonAudioFocus() => _invoke<void>('abandonAudioFocus');

  @override
  Future<bool> openBatterySettings() async =>
      (await _invoke<bool>('openBatterySettings')) ?? false;

  @override
  Future<StorageSpace?> getStorageSpace(String path) async {
    final map = await _invoke<Map>('getStorageSpace', {'path': path});
    if (map == null) return null;
    return StorageSpace(
      freeBytes: (map['free'] as num?)?.toInt() ?? 0,
      totalBytes: (map['total'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<bool> generateThumbnail(
    String videoPath,
    String outPath, {
    double atFraction = 0.1,
    int maxWidth = 640,
  }) async =>
      (await _invoke<bool>('generateThumbnail', {
        'path': videoPath,
        'outPath': outPath,
        'atFraction': atFraction.clamp(0.0, 1.0),
        'maxWidth': maxWidth,
      })) ??
      false;

  @override
  Future<int?> getVideoDurationMs(String videoPath) async =>
      (await _invoke<num>('getVideoDurationMs', {'path': videoPath}))?.toInt();

  @override
  Stream<NativeEvent> get events => _events ??= _eventsChannel
      .receiveBroadcastStream()
      .handleError((Object e) => debugPrint('Native events error: $e'))
      .map(NativeEvent.fromMap)
      .where((e) => e != null)
      .cast<NativeEvent>()
      .asBroadcastStream();
}

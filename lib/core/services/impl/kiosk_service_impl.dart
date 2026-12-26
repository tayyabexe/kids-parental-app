import 'dart:async';

import '../../native/native_bridge.dart';
import '../kiosk_service.dart';
import '../models/kiosk.dart';

/// Real [KioskService]: volume mapping through the parent ceiling (VOLM-03)
/// and audio focus (REST-04), over the native bridge.
class KioskServiceImpl implements KioskService {
  KioskServiceImpl(this._bridge, this._ceilingPercent);

  final NativeBridge _bridge;

  /// Current ceiling (percent) while a session runs, else null (= 100%).
  final int? Function() _ceilingPercent;

  double get _ceiling => ((_ceilingPercent() ?? 100).clamp(0, 100)) / 100.0;

  double _toChild(double device) =>
      _ceiling <= 0 ? 0 : (device / _ceiling).clamp(0.0, 1.0);

  @override
  Future<KioskCapabilities> capabilities() => _bridge.getKioskCapabilities();

  @override
  Future<double> mediaVolume() => _bridge.getMediaVolume();

  @override
  Future<double> childVolume() async => _toChild(await _bridge.getMediaVolume());

  @override
  Future<void> setChildVolume(double sliderValue) =>
      _bridge.setMediaVolume(sliderValue.clamp(0.0, 1.0) * _ceiling);

  @override
  Stream<double> watchChildVolume() async* {
    yield await childVolume();
    yield* _bridge.events
        .where((e) => e is VolumeChangedEvent)
        .map((e) => _toChild((e as VolumeChangedEvent).fraction));
  }

  @override
  Future<bool> requestAudioFocus() => _bridge.requestAudioFocus();

  @override
  Future<void> abandonAudioFocus() => _bridge.abandonAudioFocus();

  @override
  Stream<AudioFocusChange> audioFocusChanges() => _bridge.events
      .where((e) => e is AudioFocusEvent)
      .map((e) => (e as AudioFocusEvent).change);

  @override
  Future<bool> openBatterySettings() => _bridge.openBatterySettings();
}

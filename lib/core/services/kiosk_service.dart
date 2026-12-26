import 'models/kiosk.dart';

/// Device restrictions and audio (REST-01..04, VOLM-01..03). Most screens
/// never call this directly: `SessionService` applies kiosk + ceiling. The
/// player uses the volume and audio-focus members.
abstract interface class KioskService {
  Future<KioskCapabilities> capabilities();

  /// Current media volume as 0..1 of the device maximum.
  Future<double> mediaVolume();

  /// Child slider position 0..1, already mapped through the ceiling
  /// (VOLM-03): 1.0 means "at the parent's maximum".
  Future<double> childVolume();

  /// Sets the media volume from the child slider (0..1 -> 0..ceiling).
  Future<void> setChildVolume(double sliderValue);

  /// Emits the child slider value whenever the device volume changes
  /// (hardware keys are clamped natively while in Kids Mode).
  Stream<double> watchChildVolume();

  /// Call before playback starts. Returns false if Android refused focus
  /// (e.g. during a phone call) — then do not start playing.
  Future<bool> requestAudioFocus();
  Future<void> abandonAudioFocus();

  /// Focus changes. Pause on `loss`/`lossTransient` (incoming call, REST-04).
  Stream<AudioFocusChange> audioFocusChanges();

  /// Opens Android's battery-optimisation settings so the parent can keep
  /// the app alive on aggressive phones (Infinix, Tecno; REST-03). Parent
  /// area only. Returns false if no settings screen could be opened.
  Future<bool> openBatterySettings();
}

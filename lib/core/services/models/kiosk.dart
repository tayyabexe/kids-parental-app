import 'package:flutter/foundation.dart';

/// What the phone allows for locking (REST-02).
@immutable
class KioskCapabilities {
  const KioskCapabilities({
    this.isDeviceOwner = false,
    this.isLockTaskPermitted = false,
    this.sdkInt = 0,
    this.manufacturer = '',
  });

  /// This app is the device owner (set with adb dpm set-device-owner).
  final bool isDeviceOwner;

  /// Lock task is allowed for this package.
  final bool isLockTaskPermitted;
  final int sdkInt;

  /// Lower-case manufacturer, e.g. `infinix`, `tecno` (REST-03 hints).
  final String manufacturer;

  bool get canLockTask => isLockTaskPermitted;

  /// Infinix / Tecno / itel (Transsion) phones kill background work hard.
  bool get isAggressiveBatteryVendor =>
      const {'infinix', 'tecno', 'itel', 'xiaomi', 'oppo', 'vivo', 'realme'}
          .contains(manufacturer);

  @override
  bool operator ==(Object other) =>
      other is KioskCapabilities &&
      other.isDeviceOwner == isDeviceOwner &&
      other.isLockTaskPermitted == isLockTaskPermitted &&
      other.sdkInt == sdkInt &&
      other.manufacturer == manufacturer;
  @override
  int get hashCode =>
      Object.hash(isDeviceOwner, isLockTaskPermitted, sdkInt, manufacturer);
}

/// Audio focus changes from Android (REST-04). The player pauses on
/// [loss] and [lossTransient] (e.g. an incoming call) and may resume on
/// [gain] if it was paused by focus loss.
enum AudioFocusChange { gain, loss, lossTransient, lossTransientCanDuck }

/// Free / total space of the app's storage volume.
@immutable
class StorageSpace {
  const StorageSpace({required this.freeBytes, required this.totalBytes});
  final int freeBytes;
  final int totalBytes;
}

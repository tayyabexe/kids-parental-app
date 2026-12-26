import 'package:flutter/foundation.dart';

/// Storage numbers for the parent dashboard.
@immutable
class StorageStats {
  const StorageStats({
    required this.usedBytes,
    required this.freeBytes,
    required this.totalBytes,
    required this.videoCount,
  });

  /// Bytes used by this app's videos and thumbnails.
  final int usedBytes;

  /// Free bytes on the phone's storage volume.
  final int freeBytes;
  final int totalBytes;

  /// Number of saved videos (any status).
  final int videoCount;

  /// Low when under 1 GB or under 10% free: show the orange warning card.
  bool get isLow =>
      freeBytes < 1024 * 1024 * 1024 ||
      (totalBytes > 0 && freeBytes / totalBytes < 0.10);

  double get usedFractionOfDevice =>
      totalBytes <= 0 ? 0 : ((totalBytes - freeBytes) / totalBytes).clamp(0, 1);
}

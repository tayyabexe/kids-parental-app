import 'package:flutter/foundation.dart';

/// How strongly Kids Mode locks the phone (REST-01/02).
enum KioskLevel {
  /// Level 1: immersive full screen, back blocked, PIN to exit. Works on
  /// every phone.
  standard,

  /// Level 2: Android Lock Task (screen pinning by a device-owner policy).
  /// Only used when `KioskCapabilities.canLockTask` is true; otherwise the
  /// app silently falls back to [standard].
  lockTask,
}

/// Premium daily window in which Kids Mode is allowed. Outside it (for
/// example after bedtime) a session cannot start, and a running session ends
/// as `SessionExpiredReason.outsideSchedule`.
@immutable
class KidsSchedule {
  const KidsSchedule({
    this.enabled = false,
    this.startMinute = 7 * 60,
    this.endMinute = 20 * 60,
    this.days = const {1, 2, 3, 4, 5, 6, 7},
  });

  final bool enabled;

  /// Minutes after local midnight, 0..1439.
  final int startMinute;

  /// Bedtime: minutes after local midnight, 1..1440. If smaller than
  /// [startMinute] the window crosses midnight.
  final int endMinute;

  /// ISO weekdays (1 = Monday .. 7 = Sunday) on which kids mode is allowed.
  final Set<int> days;

  /// Whether [at] falls inside the allowed window. Always true when disabled.
  bool allows(DateTime at) {
    if (!enabled) return true;
    final minute = at.hour * 60 + at.minute;
    if (startMinute <= endMinute) {
      return days.contains(at.weekday) &&
          minute >= startMinute &&
          minute < endMinute;
    }
    // Window crosses midnight: e.g. 18:00 -> 01:00.
    if (minute >= startMinute) return days.contains(at.weekday);
    if (minute < endMinute) {
      final yesterday = at.weekday == 1 ? 7 : at.weekday - 1;
      return days.contains(yesterday);
    }
    return false;
  }

  /// The next moment the window closes after [from], or null if not inside
  /// the window / disabled.
  DateTime? windowEndAfter(DateTime from) {
    if (!enabled || !allows(from)) return null;
    final minute = from.hour * 60 + from.minute;
    final midnight = DateTime(from.year, from.month, from.day);
    if (startMinute <= endMinute || minute < endMinute) {
      return midnight.add(Duration(minutes: endMinute));
    }
    return midnight.add(Duration(days: 1, minutes: endMinute));
  }

  KidsSchedule copyWith({
    bool? enabled,
    int? startMinute,
    int? endMinute,
    Set<int>? days,
  }) =>
      KidsSchedule(
        enabled: enabled ?? this.enabled,
        startMinute: startMinute ?? this.startMinute,
        endMinute: endMinute ?? this.endMinute,
        days: days ?? this.days,
      );

  Map<String, Object?> toJson() => {
        'enabled': enabled,
        'start': startMinute,
        'end': endMinute,
        'days': days.toList()..sort(),
      };

  factory KidsSchedule.fromJson(Map<String, Object?> json) => KidsSchedule(
        enabled: json['enabled'] as bool? ?? false,
        startMinute: (json['start'] as num?)?.toInt() ?? 7 * 60,
        endMinute: (json['end'] as num?)?.toInt() ?? 20 * 60,
        days: ((json['days'] as List?) ?? const [1, 2, 3, 4, 5, 6, 7])
            .map((e) => (e as num).toInt())
            .toSet(),
      );

  @override
  bool operator ==(Object other) =>
      other is KidsSchedule &&
      other.enabled == enabled &&
      other.startMinute == startMinute &&
      other.endMinute == endMinute &&
      setEquals(other.days, days);

  @override
  int get hashCode => Object.hash(
      enabled, startMinute, endMinute, Object.hashAllUnordered(days));
}

/// Parent settings (single row). Watch `parentSettingsProvider`.
@immutable
class ParentSettings {
  const ParentSettings({
    this.defaultSessionMinutes = 30,
    this.maxVolumePercent = 50,
    this.autoplayNext = false,
    this.kioskLevel = KioskLevel.standard,
    this.sessionPresetsMinutes = const [30],
    this.schedule = const KidsSchedule(),
    this.activeProfileId = defaultProfileId,
    this.keepScreenOn = true,
  });

  static const String defaultProfileId = 'default';

  /// Pre-selected duration on the session setup screen (SESS-01).
  final int defaultSessionMinutes;

  /// Volume ceiling 0..100 (VOLM-01).
  final int maxVolumePercent;

  /// Play the next video of the same category when one ends (PLAY-04).
  final bool autoplayNext;
  final KioskLevel kioskLevel;

  /// Saved quick-pick durations. Free tier keeps 1, Premium up to 6.
  final List<int> sessionPresetsMinutes;

  /// Premium daily schedule / bedtime.
  final KidsSchedule schedule;

  /// Child profile whose catalog and history Kids Mode uses.
  final String activeProfileId;

  /// Keep the screen awake while in Kids Mode.
  final bool keepScreenOn;

  ParentSettings copyWith({
    int? defaultSessionMinutes,
    int? maxVolumePercent,
    bool? autoplayNext,
    KioskLevel? kioskLevel,
    List<int>? sessionPresetsMinutes,
    KidsSchedule? schedule,
    String? activeProfileId,
    bool? keepScreenOn,
  }) =>
      ParentSettings(
        defaultSessionMinutes:
            defaultSessionMinutes ?? this.defaultSessionMinutes,
        maxVolumePercent: maxVolumePercent ?? this.maxVolumePercent,
        autoplayNext: autoplayNext ?? this.autoplayNext,
        kioskLevel: kioskLevel ?? this.kioskLevel,
        sessionPresetsMinutes:
            sessionPresetsMinutes ?? this.sessionPresetsMinutes,
        schedule: schedule ?? this.schedule,
        activeProfileId: activeProfileId ?? this.activeProfileId,
        keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      );

  @override
  bool operator ==(Object other) =>
      other is ParentSettings &&
      other.defaultSessionMinutes == defaultSessionMinutes &&
      other.maxVolumePercent == maxVolumePercent &&
      other.autoplayNext == autoplayNext &&
      other.kioskLevel == kioskLevel &&
      listEquals(other.sessionPresetsMinutes, sessionPresetsMinutes) &&
      other.schedule == schedule &&
      other.activeProfileId == activeProfileId &&
      other.keepScreenOn == keepScreenOn;

  @override
  int get hashCode => Object.hash(
      defaultSessionMinutes,
      maxVolumePercent,
      autoplayNext,
      kioskLevel,
      Object.hashAll(sessionPresetsMinutes),
      schedule,
      activeProfileId,
      keepScreenOn);
}

import 'package:flutter/foundation.dart';

/// Why a session is over.
enum SessionExpiredReason {
  /// The chosen duration was used up (SESS-03).
  timeUp,

  /// The Premium schedule window closed (bedtime) or kids mode was entered
  /// outside allowed hours.
  outsideSchedule,
}

/// Kids Mode session state. Watch `sessionStateProvider`.
///
/// Router rule: [SessionActive] -> kids area only; [SessionExpired] ->
/// "Screen Time Over" screen (PIN to extend or end); [SessionInactive] ->
/// normal app (welcome / parent area).
@immutable
sealed class SessionState {
  const SessionState();
}

class SessionInactive extends SessionState {
  const SessionInactive();

  @override
  bool operator ==(Object other) => other is SessionInactive;
  @override
  int get hashCode => 0;
}

class SessionActive extends SessionState {
  const SessionActive({
    required this.total,
    required this.remaining,
    required this.maxVolumePercent,
    required this.profileId,
    required this.startedAt,
  });

  /// Full length including extensions.
  final Duration total;

  /// Time left, never negative. Updated every second.
  final Duration remaining;
  final int maxVolumePercent;
  final String profileId;

  /// Wall-clock start, for display only (never used for the countdown).
  final DateTime startedAt;

  Duration get elapsed => total - remaining;

  /// 0..1 of the session used.
  double get fractionUsed => total.inMilliseconds <= 0
      ? 1
      : (elapsed.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);

  /// True in the last 2 minutes: show the "almost time" hint.
  bool get isEnding => remaining <= const Duration(minutes: 2);

  @override
  bool operator ==(Object other) =>
      other is SessionActive &&
      other.total == total &&
      other.remaining == remaining &&
      other.maxVolumePercent == maxVolumePercent &&
      other.profileId == profileId;
  @override
  int get hashCode =>
      Object.hash(total, remaining, maxVolumePercent, profileId);
}

class SessionExpired extends SessionState {
  const SessionExpired({
    required this.reason,
    required this.total,
    required this.profileId,
  });
  final SessionExpiredReason reason;
  final Duration total;
  final String profileId;

  @override
  bool operator ==(Object other) =>
      other is SessionExpired &&
      other.reason == reason &&
      other.total == total &&
      other.profileId == profileId;
  @override
  int get hashCode => Object.hash(reason, total, profileId);
}

/// Parameters chosen on the session setup screen (SESS-01, VOLM-01).
@immutable
class SessionConfig {
  const SessionConfig({
    required this.duration,
    required this.maxVolumePercent,
    this.profileId,
  });
  final Duration duration;
  final int maxVolumePercent;

  /// Null = the active profile from settings.
  final String? profileId;
}

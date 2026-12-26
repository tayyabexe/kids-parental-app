import 'models/session_state.dart';

/// Kids Mode session timer (SESS-01..04) and the kiosk it drives.
///
/// The countdown uses Android `SystemClock.elapsedRealtime()`, persisted with
/// the boot count, so killing the app or changing the clock does not reset
/// it; after a reboot the time already used is carried over.
abstract interface class SessionService {
  /// Emits the current state immediately, then every second while active.
  Stream<SessionState> watch();

  SessionState get current;

  /// Starts Kids Mode: saves the session, applies the volume ceiling and
  /// immersive / lock-task mode. Caller must have verified the parent.
  /// Throws `ValidationException` (duration <1 min or >12 h) and returns
  /// [SessionExpired] with `outsideSchedule` if the schedule forbids it now.
  Future<SessionState> start(SessionConfig config);

  /// Adds time to an active or expired session (PIN checked by the caller).
  Future<SessionState> extend(Duration extra);

  /// Ends the session and releases every restriction (PIN checked by the
  /// caller). SESS-04.
  Future<void> end();

  /// Re-reads persisted state (called on app start / resume). Re-applies
  /// kiosk and volume ceiling if a session is still running.
  Future<SessionState> restore();
}

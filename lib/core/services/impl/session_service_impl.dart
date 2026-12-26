import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../database/app_database.dart';
import '../../native/native_bridge.dart';
import '../models/errors.dart';
import '../models/parent_settings.dart';
import '../models/session_state.dart';
import '../session_service.dart';
import '../settings_service.dart';

/// Persisted session record. All countdown math uses the monotonic clock
/// (`elapsedRealtime`) plus the boot count; wall time is only a fallback
/// when the native clock is unavailable.
@immutable
class SessionRecord {
  const SessionRecord({
    required this.totalMs,
    required this.consumedMs,
    required this.segStartElapsed,
    required this.segBoot,
    required this.segStartWall,
    required this.lastSeenElapsed,
    required this.maxVolumePercent,
    required this.profileId,
    required this.startedAtWall,
    required this.sessionLogId,
    this.expiredReason,
  });

  final int totalMs;

  /// Time used by finished segments (before a reboot / an expiry).
  final int consumedMs;

  /// Start of the running segment on the monotonic clock; null = frozen
  /// (expired, waiting for the parent).
  final int? segStartElapsed;
  final int? segBoot;
  final int segStartWall;

  /// Last checkpoint on the monotonic clock (for carry-over after reboot).
  final int? lastSeenElapsed;
  final int maxVolumePercent;
  final String profileId;
  final int startedAtWall;
  final int? sessionLogId;
  final SessionExpiredReason? expiredReason;

  bool get running => expiredReason == null;

  SessionRecord copyWith({
    int? totalMs,
    int? consumedMs,
    int? segStartElapsed,
    int? segBoot,
    int? segStartWall,
    int? lastSeenElapsed,
    SessionExpiredReason? expiredReason,
    bool clearSegment = false,
    bool clearExpired = false,
  }) =>
      SessionRecord(
        totalMs: totalMs ?? this.totalMs,
        consumedMs: consumedMs ?? this.consumedMs,
        segStartElapsed:
            clearSegment ? null : (segStartElapsed ?? this.segStartElapsed),
        segBoot: clearSegment ? null : (segBoot ?? this.segBoot),
        segStartWall: segStartWall ?? this.segStartWall,
        lastSeenElapsed: lastSeenElapsed ?? this.lastSeenElapsed,
        maxVolumePercent: maxVolumePercent,
        profileId: profileId,
        startedAtWall: startedAtWall,
        sessionLogId: sessionLogId,
        expiredReason:
            clearExpired ? null : (expiredReason ?? this.expiredReason),
      );

  Map<String, Object?> toJson() => {
        'v': 1,
        'total': totalMs,
        'consumed': consumedMs,
        'segStart': segStartElapsed,
        'segBoot': segBoot,
        'segWall': segStartWall,
        'lastSeen': lastSeenElapsed,
        'vol': maxVolumePercent,
        'profile': profileId,
        'started': startedAtWall,
        'log': sessionLogId,
        'expired': expiredReason?.name,
      };

  static SessionRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    try {
      final exp = raw['expired'] as String?;
      return SessionRecord(
        totalMs: (raw['total'] as num).toInt(),
        consumedMs: (raw['consumed'] as num).toInt(),
        segStartElapsed: (raw['segStart'] as num?)?.toInt(),
        segBoot: (raw['segBoot'] as num?)?.toInt(),
        segStartWall: (raw['segWall'] as num).toInt(),
        lastSeenElapsed: (raw['lastSeen'] as num?)?.toInt(),
        maxVolumePercent: (raw['vol'] as num).toInt(),
        profileId: raw['profile'] as String? ?? ParentSettings.defaultProfileId,
        startedAtWall: (raw['started'] as num).toInt(),
        sessionLogId: (raw['log'] as num?)?.toInt(),
        expiredReason: exp == null
            ? null
            : SessionExpiredReason.values.firstWhere((r) => r.name == exp,
                orElse: () => SessionExpiredReason.timeUp),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Clock readings at one moment.
typedef ClockSample = ({int? elapsed, int? boot, int wall});

/// Pure countdown math (unit-tested): time used so far by [r] at [now], and
/// the record re-based after a reboot.
({int consumedMs, SessionRecord record}) computeConsumed(
    SessionRecord r, ClockSample now) {
  final segStart = r.segStartElapsed;
  if (!r.running) return (consumedMs: r.consumedMs, record: r);
  if (segStart != null && now.elapsed != null) {
    final rebooted = (r.segBoot != null && now.boot != null)
        ? r.segBoot != now.boot
        : now.elapsed! < segStart;
    if (!rebooted) {
      return (consumedMs: r.consumedMs + (now.elapsed! - segStart), record: r);
    }
    // Reboot: keep what was used up to the last checkpoint and start a new
    // segment now. Power-off time is not charged; nothing is reset.
    final lastSeen = r.lastSeenElapsed ?? segStart;
    final carried = r.consumedMs + (lastSeen - segStart).clamp(0, r.totalMs);
    final rebased = r.copyWith(
      consumedMs: carried,
      segStartElapsed: now.elapsed,
      segBoot: now.boot,
      segStartWall: now.wall,
      lastSeenElapsed: now.elapsed,
    );
    return (consumedMs: carried, record: rebased);
  }
  // No monotonic clock (non-Android): wall clock, never negative.
  final seg = (now.wall - r.segStartWall).clamp(0, 1 << 40);
  return (consumedMs: r.consumedMs + seg, record: r);
}

/// Real [SessionService] (SESS-01..04, REST-01/02, VOLM-02).
class SessionServiceImpl implements SessionService {
  SessionServiceImpl({
    required this._bridge,
    required this._storage,
    required this._settings,
    this._db,
    this.autoTick = true,
    this.checkpointEvery = const Duration(seconds: 5),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  static const String storageKey = 'kids_session_v1';

  final NativeBridge _bridge;
  final FlutterSecureStorage _storage;
  final SettingsService _settings;
  final AppDatabase? _db;
  final bool autoTick;
  final Duration checkpointEvery;
  final DateTime Function() _now;

  SessionRecord? _record;
  SessionState _state = const SessionInactive();
  final StreamController<SessionState> _controller =
      StreamController<SessionState>.broadcast();
  Timer? _timer;
  int _lastCheckpointWall = 0;
  KidsSchedule _schedule = const KidsSchedule();
  bool _restored = false;
  Future<void> _lock = Future.value();

  /// Serialises state changes (tick vs. user actions).
  Future<T> _serial<T>(Future<T> Function() f) {
    final c = Completer<T>();
    _lock = _lock.then((_) => f().then(c.complete, onError: c.completeError));
    return c.future;
  }

  @override
  SessionState get current => _state;

  @override
  Stream<SessionState> watch() async* {
    if (!_restored) await restore();
    yield _state;
    yield* _controller.stream;
  }

  void _emit(SessionState s) {
    if (s == _state) return;
    _state = s;
    if (!_controller.isClosed) _controller.add(s);
  }

  Future<ClockSample> _sample() async => (
        elapsed: await _bridge.elapsedRealtimeMs(),
        boot: await _bridge.bootCount(),
        wall: _now().millisecondsSinceEpoch,
      );

  Future<void> _persist(SessionRecord? r) async {
    _record = r;
    if (r == null) {
      await _storage.delete(key: storageKey);
    } else {
      await _storage.write(key: storageKey, value: jsonEncode(r.toJson()));
    }
  }

  @override
  Future<SessionState> restore() => _serial(() async {
        _restored = true;
        final raw = await _storage.read(key: storageKey);
        SessionRecord? r;
        if (raw != null) {
          try {
            r = SessionRecord.fromJson(jsonDecode(raw));
          } catch (_) {
            r = null;
          }
        }
        if (r == null) {
          _emit(const SessionInactive());
          return _state;
        }
        _record = r;
        _schedule = (await _settings.get()).schedule;
        await _applyKiosk(r.maxVolumePercent);
        await _evaluate(forcePersist: true);
        if (_state is SessionActive) _startTimer();
        return _state;
      });

  @override
  Future<SessionState> start(SessionConfig config) => _serial(() async {
        if (config.duration < const Duration(minutes: 1) ||
            config.duration > const Duration(hours: 12)) {
          throw const ValidationException(
              'Pick a time between 1 minute and 12 hours.');
        }
        if (config.maxVolumePercent < 0 || config.maxVolumePercent > 100) {
          throw const ValidationException('Volume must be between 0% and 100%.');
        }
        final settings = await _settings.get();
        _schedule = settings.schedule;
        final profileId = config.profileId ?? settings.activeProfileId;
        if (profileId != settings.activeProfileId) {
          await _settings.update((s) => s.copyWith(activeProfileId: profileId));
        }
        final now = await _sample();
        int? logId;
        final db = _db;
        if (db != null) {
          logId = await db.into(db.kidsSessions).insert(
              KidsSessionsCompanion.insert(
                  profileId: profileId,
                  startedAt: DateTime.fromMillisecondsSinceEpoch(now.wall),
                  plannedMinutes: config.duration.inMinutes));
        }
        final r = SessionRecord(
          totalMs: config.duration.inMilliseconds,
          consumedMs: 0,
          segStartElapsed: now.elapsed,
          segBoot: now.boot,
          segStartWall: now.wall,
          lastSeenElapsed: now.elapsed,
          maxVolumePercent: config.maxVolumePercent,
          profileId: profileId,
          startedAtWall: now.wall,
          sessionLogId: logId,
          expiredReason: _schedule.allows(_now())
              ? null
              : SessionExpiredReason.outsideSchedule,
        );
        await _persist(r);
        await _applyKiosk(config.maxVolumePercent,
            keepScreenOn: settings.keepScreenOn,
            lockTask: settings.kioskLevel == KioskLevel.lockTask);
        await _evaluate();
        if (_state is SessionActive) _startTimer();
        return _state;
      });

  @override
  Future<SessionState> extend(Duration extra) => _serial(() async {
        final r = _record;
        if (r == null || extra <= Duration.zero) return _state;
        final now = await _sample();
        if (r.running) {
          await _persist(r.copyWith(totalMs: r.totalMs + extra.inMilliseconds));
        } else {
          // Resume a frozen (expired) session with the extra time.
          await _persist(r.copyWith(
            totalMs: r.consumedMs + extra.inMilliseconds,
            segStartElapsed: now.elapsed,
            segBoot: now.boot,
            segStartWall: now.wall,
            lastSeenElapsed: now.elapsed,
            clearExpired: true,
          ));
        }
        _schedule = (await _settings.get()).schedule;
        await _evaluate();
        if (_state is SessionActive) _startTimer();
        return _state;
      });

  @override
  Future<void> end() => _serial(() async {
        _timer?.cancel();
        _timer = null;
        final r = _record;
        final db = _db;
        if (r?.sessionLogId != null && db != null) {
          await (db.update(db.kidsSessions)
                ..where((s) => s.id.equals(r!.sessionLogId!)))
              .write(KidsSessionsCompanion(endedAt: Value(_now())));
        }
        await _persist(null);
        await _bridge.setVolumeCeiling(null);
        await _bridge.stopLockTask();
        await _bridge.exitKidsMode();
        await _bridge.abandonAudioFocus();
        _emit(const SessionInactive());
      });

  /// One countdown step (called every second by the timer; public for tests).
  Future<void> tick() => _serial(() => _evaluate());

  Future<void> _applyKiosk(int maxVolume,
      {bool keepScreenOn = true, bool lockTask = false}) async {
    await _bridge.setVolumeCeiling(maxVolume);
    await _bridge.enterKidsMode(keepScreenOn: keepScreenOn);
    if (lockTask) {
      final caps = await _bridge.getKioskCapabilities();
      if (caps.canLockTask) await _bridge.startLockTask();
    }
  }

  Future<void> _evaluate({bool forcePersist = false}) async {
    var r = _record;
    if (r == null) {
      _emit(const SessionInactive());
      return;
    }
    final now = await _sample();
    final computed = computeConsumed(r, now);
    var changed = !identical(computed.record, r);
    r = computed.record;
    final consumed = computed.consumedMs;

    SessionExpiredReason? reason = r.expiredReason;
    if (reason == null) {
      if (consumed >= r.totalMs) {
        reason = SessionExpiredReason.timeUp;
      } else if (!_schedule.allows(_now())) {
        reason = SessionExpiredReason.outsideSchedule;
      }
      if (reason != null) {
        // Freeze: remember the time used, stop the segment.
        r = r.copyWith(
            consumedMs: consumed.clamp(0, r.totalMs),
            expiredReason: reason,
            clearSegment: true);
        changed = true;
      }
    }

    if (reason != null) {
      _timer?.cancel();
      _timer = null;
      if (changed || forcePersist) await _persist(r);
      _emit(SessionExpired(
          reason: reason,
          total: Duration(milliseconds: r.totalMs),
          profileId: r.profileId));
      return;
    }

    if (changed ||
        forcePersist ||
        now.wall - _lastCheckpointWall >= checkpointEvery.inMilliseconds) {
      _lastCheckpointWall = now.wall;
      await _persist(r.copyWith(lastSeenElapsed: now.elapsed));
    }
    final remainingMs = (r.totalMs - consumed).clamp(0, r.totalMs);
    _emit(SessionActive(
      total: Duration(milliseconds: r.totalMs),
      remaining: Duration(seconds: (remainingMs / 1000).ceil()),
      maxVolumePercent: r.maxVolumePercent,
      profileId: r.profileId,
      startedAt: DateTime.fromMillisecondsSinceEpoch(r.startedAtWall),
    ));
  }

  void _startTimer() {
    if (!autoTick) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  Future<void> dispose() async {
    _timer?.cancel();
    await _controller.close();
  }
}

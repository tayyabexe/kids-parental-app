import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/database/app_database.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_native_bridge.dart';
import 'package:kids_cartoon_hub/core/services/fakes/in_memory_secure_storage.dart';
import 'package:kids_cartoon_hub/core/services/impl/session_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/impl/settings_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/models/errors.dart';
import 'package:kids_cartoon_hub/core/services/models/kiosk.dart';
import 'package:kids_cartoon_hub/core/services/models/parent_settings.dart';
import 'package:kids_cartoon_hub/core/services/models/session_state.dart';

void main() {
  late AppDatabase db;
  late FakeNativeBridge bridge;
  late InMemorySecureStorage storage;
  late SettingsServiceImpl settings;
  late DateTime wall;
  var premium = true;

  SessionServiceImpl make() => SessionServiceImpl(
        bridge: bridge,
        storage: storage,
        settings: settings,
        db: db,
        autoTick: false,
        checkpointEvery: Duration.zero,
        clock: () => wall,
      );

  void advance(Duration d) {
    bridge.elapsedMs = bridge.elapsedMs! + d.inMilliseconds;
    wall = wall.add(d);
  }

  setUp(() {
    premium = true;
    db = AppDatabase(NativeDatabase.memory());
    bridge = FakeNativeBridge(elapsedMs: 50000000, boot: 3);
    storage = InMemorySecureStorage();
    settings = SettingsServiceImpl(db, () => premium);
    wall = DateTime(2026, 12, 28, 10); // Monday 10:00
  });
  tearDown(() => db.close());

  const cfg = SessionConfig(duration: Duration(minutes: 30), maxVolumePercent: 40);

  test('start applies ceiling + kids mode and counts down on elapsedRealtime',
      () async {
    final s = make();
    final st = await s.start(cfg) as SessionActive;
    expect(st.remaining, const Duration(minutes: 30));
    expect(st.maxVolumePercent, 40);
    expect(bridge.ceiling, 40);
    expect(bridge.kidsMode, isTrue);
    advance(const Duration(minutes: 10));
    await s.tick();
    expect((s.current as SessionActive).remaining, const Duration(minutes: 20));
    expect(await db.select(db.kidsSessions).get(), hasLength(1));
  });

  test('changing the wall clock does not change the countdown', () async {
    final s = make();
    await s.start(cfg);
    advance(const Duration(minutes: 5));
    wall = wall.subtract(const Duration(hours: 5));
    await s.tick();
    expect((s.current as SessionActive).remaining, const Duration(minutes: 25));
    wall = wall.add(const Duration(days: 2));
    await s.tick();
    expect((s.current as SessionActive).remaining, const Duration(minutes: 25));
  });

  test('app kill + restart continues where it was', () async {
    await make().start(cfg);
    advance(const Duration(minutes: 12));
    final s2 = make();
    final st = await s2.restore() as SessionActive;
    expect(st.remaining, const Duration(minutes: 18));
    expect(bridge.calls.where((c) => c == 'enterKidsMode'), hasLength(2));
  });

  test('reboot carries used time over and keeps counting', () async {
    final s = make();
    await s.start(cfg);
    advance(const Duration(minutes: 8));
    await s.tick(); // checkpoint at 8 min
    // Phone restarts: new boot count, elapsedRealtime starts small.
    bridge.boot = 4;
    bridge.elapsedMs = 20000;
    wall = wall.add(const Duration(minutes: 3));
    final s2 = make();
    expect(((await s2.restore()) as SessionActive).remaining,
        const Duration(minutes: 22));
    advance(const Duration(minutes: 2));
    await s2.tick();
    expect((s2.current as SessionActive).remaining, const Duration(minutes: 20));
  });

  test('reboot detected without boot count (elapsed went backwards)', () async {
    bridge.boot = null;
    final s = make();
    await s.start(cfg);
    advance(const Duration(minutes: 10));
    await s.tick();
    bridge.elapsedMs = 1000;
    final s2 = make();
    expect(((await s2.restore()) as SessionActive).remaining,
        const Duration(minutes: 20));
  });

  test('expiry, still expired after restart, extend, end', () async {
    final s = make();
    await s.start(cfg);
    advance(const Duration(minutes: 31));
    await s.tick();
    final exp = s.current as SessionExpired;
    expect(exp.reason, SessionExpiredReason.timeUp);
    expect(bridge.kidsMode, isTrue, reason: 'stays locked behind Time Over');

    advance(const Duration(hours: 2));
    final s2 = make();
    expect(await s2.restore(), isA<SessionExpired>());

    final ext = await s2.extend(const Duration(minutes: 5)) as SessionActive;
    expect(ext.remaining, const Duration(minutes: 5));
    advance(const Duration(minutes: 2));
    await s2.tick();
    expect((s2.current as SessionActive).remaining, const Duration(minutes: 3));
    await s2.extend(const Duration(minutes: 10));
    expect((s2.current as SessionActive).remaining, const Duration(minutes: 13));

    await s2.end();
    expect(s2.current, isA<SessionInactive>());
    expect(bridge.ceiling, isNull);
    expect(bridge.kidsMode, isFalse);
    expect(storage.store.containsKey(SessionServiceImpl.storageKey), isFalse);
    expect((await db.select(db.kidsSessions).getSingle()).endedAt, isNotNull);
    expect(await make().restore(), isA<SessionInactive>());
  });

  test('schedule: outside hours cannot start; bedtime ends a session',
      () async {
    await settings.update((x) => x.copyWith(
        schedule: const KidsSchedule(enabled: true, startMinute: 9 * 60, endMinute: 10 * 60 + 15)));
    wall = DateTime(2026, 12, 28, 8);
    final s = make();
    final early = await s.start(cfg) as SessionExpired;
    expect(early.reason, SessionExpiredReason.outsideSchedule);
    await s.end();
    wall = DateTime(2026, 12, 28, 10);
    expect(await s.start(cfg), isA<SessionActive>());
    advance(const Duration(minutes: 16));
    await s.tick();
    expect((s.current as SessionExpired).reason, SessionExpiredReason.outsideSchedule);
  });

  test('lock task only when settings ask and a policy allows it', () async {
    await settings.update((x) => x.copyWith(kioskLevel: KioskLevel.lockTask));
    final s = make();
    await s.start(cfg);
    expect(bridge.calls, isNot(contains('startLockTask')));
    await s.end();
    bridge.caps = const KioskCapabilities(isLockTaskPermitted: true);
    await s.start(cfg);
    expect(bridge.lockTask, isTrue);
    await s.end();
    expect(bridge.lockTask, isFalse);
  });

  test('validation and profile switch', () async {
    final s = make();
    await expectLater(() => s.start(const SessionConfig(duration: Duration(seconds: 30), maxVolumePercent: 50)),
        throwsA(isA<ValidationException>()));
    await expectLater(() => s.start(const SessionConfig(duration: Duration(hours: 13), maxVolumePercent: 50)),
        throwsA(isA<ValidationException>()));
    final st = await s.start(const SessionConfig(
        duration: Duration(minutes: 15), maxVolumePercent: 30, profileId: 'kid2'));
    expect((st as SessionActive).profileId, 'kid2');
    expect((await settings.get()).activeProfileId, 'kid2');
  });

  test('watch emits restored state first', () async {
    await make().start(cfg);
    final s2 = make();
    expect(await s2.watch().first, isA<SessionActive>());
  });

  test('computeConsumed without native clock uses wall time', () {
    const r = SessionRecord(
        totalMs: 60000, consumedMs: 1000, segStartElapsed: null, segBoot: null,
        segStartWall: 1000, lastSeenElapsed: null, maxVolumePercent: 50,
        profileId: 'default', startedAtWall: 1000, sessionLogId: null);
    expect(computeConsumed(r, (elapsed: null, boot: null, wall: 11000)).consumedMs, 11000);
    expect(computeConsumed(r, (elapsed: null, boot: null, wall: 0)).consumedMs, 1000);
  });
}

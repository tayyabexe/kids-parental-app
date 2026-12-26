import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/database/app_database.dart';
import 'package:kids_cartoon_hub/core/services/impl/settings_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/models/errors.dart';
import 'package:kids_cartoon_hub/core/services/models/parent_settings.dart';

void main() {
  late AppDatabase db;
  var premium = false;
  late SettingsServiceImpl svc;

  setUp(() {
    premium = false;
    db = AppDatabase(NativeDatabase.memory());
    svc = SettingsServiceImpl(db, () => premium);
  });
  tearDown(() => db.close());

  test('defaults and round trip', () async {
    final s = await svc.get();
    expect(s.maxVolumePercent, 50);
    expect(s.autoplayNext, isFalse);
    expect(s.sessionPresetsMinutes, [30]);
    final n = await svc.update((s) => s.copyWith(
        maxVolumePercent: 40, autoplayNext: false, kioskLevel: KioskLevel.lockTask));
    expect(n.maxVolumePercent, 40);
    expect(n.autoplayNext, isFalse);
    expect(n.kioskLevel, KioskLevel.lockTask);
    expect((await svc.watch().first).maxVolumePercent, 40);
  });

  test('validation', () async {
    await expectLater(() => svc.update((s) => s.copyWith(maxVolumePercent: 101)),
        throwsA(isA<ValidationException>()));
    await expectLater(() => svc.update((s) => s.copyWith(defaultSessionMinutes: 0)),
        throwsA(isA<ValidationException>()));
  });

  test('schedules and extra presets need Premium', () async {
    const sched = KidsSchedule(enabled: true, startMinute: 8 * 60, endMinute: 19 * 60);
    await expectLater(() => svc.update((s) => s.copyWith(schedule: sched)),
        throwsA(isA<PremiumRequiredException>()));
    await expectLater(() => svc.update((s) => s.copyWith(sessionPresetsMinutes: [15, 30])),
        throwsA(isA<PremiumRequiredException>()));
    premium = true;
    final s = await svc.update((s) =>
        s.copyWith(schedule: sched, sessionPresetsMinutes: [15, 30, 60]));
    expect(s.schedule, sched);
    expect(s.sessionPresetsMinutes, [15, 30, 60]);
    premium = false; // lapsed: features switch off but are not deleted
    final lapsed = await svc.get();
    expect(lapsed.schedule.enabled, isFalse);
    expect(lapsed.sessionPresetsMinutes, [15]);
  });

  test('KidsSchedule.allows incl. crossing midnight and days', () {
    const s = KidsSchedule(enabled: true, startMinute: 7 * 60, endMinute: 20 * 60, days: {1, 2, 3, 4, 5});
    expect(s.allows(DateTime(2026, 12, 28, 12)), isTrue); // Monday
    expect(s.allows(DateTime(2026, 12, 28, 20, 0)), isFalse);
    expect(s.allows(DateTime(2026, 12, 27, 12)), isFalse); // Sunday
    expect(s.windowEndAfter(DateTime(2026, 12, 28, 12)), DateTime(2026, 12, 28, 20));
    const night = KidsSchedule(enabled: true, startMinute: 18 * 60, endMinute: 60);
    expect(night.allows(DateTime(2026, 12, 28, 23)), isTrue);
    expect(night.allows(DateTime(2026, 12, 29, 0, 30)), isTrue);
    expect(night.allows(DateTime(2026, 12, 29, 2)), isFalse);
    expect(night.windowEndAfter(DateTime(2026, 12, 28, 23)), DateTime(2026, 12, 29, 1));
    expect(const KidsSchedule().allows(DateTime(2026, 1, 1, 3)), isTrue);
  });
}

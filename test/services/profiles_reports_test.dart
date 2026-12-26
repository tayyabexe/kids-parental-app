import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/database/app_database.dart';
import 'package:kids_cartoon_hub/core/services/impl/profiles_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/impl/reports_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/impl/settings_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/models/errors.dart';

void main() {
  late AppDatabase db;
  late SettingsServiceImpl settings;
  late ProfilesServiceImpl profiles;
  var premium = false;

  setUp(() {
    premium = false;
    db = AppDatabase(NativeDatabase.memory());
    settings = SettingsServiceImpl(db, () => premium);
    profiles = ProfilesServiceImpl(db, settings, () => premium);
  });
  tearDown(() => db.close());

  test('default profile exists; more need Premium; active switching', () async {
    final list = await profiles.watchProfiles().first;
    expect(list.single.isDefault, isTrue);
    await expectLater(profiles.create(name: 'Ali'), throwsA(isA<PremiumRequiredException>()));
    premium = true;
    final ali = await profiles.create(name: ' Ali ', avatarKey: 'bear');
    expect(ali.name, 'Ali');
    await expectLater(profiles.create(name: ''), throwsA(isA<ValidationException>()));
    await profiles.setActive(ali.id);
    expect((await profiles.watchActive().first).id, ali.id);
    final upd = await profiles.update(ali.id, name: 'Aliya');
    expect(upd.name, 'Aliya');
    premium = false;
    await expectLater(profiles.setActive(ali.id), throwsA(isA<PremiumRequiredException>()));
    await profiles.delete(ali.id);
    expect((await settings.get()).activeProfileId, 'default');
    expect((await profiles.watchProfiles().first), hasLength(1));
    await profiles.delete('default'); // ignored
    expect((await profiles.watchProfiles().first), hasLength(1));
  });

  test('premium cap is 6 profiles', () async {
    premium = true;
    for (var i = 0; i < 5; i++) {
      await profiles.create(name: 'Kid $i');
    }
    await expectLater(profiles.create(name: 'Seven'), throwsA(isA<ValidationException>()));
  });

  test('reports aggregate real watch time per day, category, video', () async {
    final now = DateTime(2026, 12, 26, 18);
    final reports = ReportsServiceImpl(db, clock: () => now);
    expect((await reports.watchReport().first).isEmpty, isTrue);
    Future<void> ev(String vid, String cat, int minutes, DateTime at,
            {bool done = false, String profile = 'default'}) =>
        db.into(db.watchEvents).insert(WatchEventsCompanion.insert(
            videoId: vid, profileId: profile, categoryId: cat,
            videoTitle: 'T$vid', watchedAt: at, watchedMs: minutes * 60000,
            completed: Value(done)));
    await ev('a', 'animals', 10, now);
    await ev('a', 'animals', 0, now, done: true);
    await ev('b', 'comedy', 25, now.subtract(const Duration(days: 1)));
    await ev('c', 'comedy', 5, now.subtract(const Duration(days: 2)), profile: 'kid2');
    await ev('old', 'comedy', 99, now.subtract(const Duration(days: 30)));
    await db.into(db.kidsSessions).insert(KidsSessionsCompanion.insert(
        profileId: 'default', startedAt: now, plannedMinutes: 30));

    final r = await reports.watchReport(days: 7).first;
    expect(r.days, hasLength(7));
    expect(r.days.last.watchedMs, 10 * 60000);
    expect(r.days[5].watchedMs, 25 * 60000);
    expect(r.totalWatchedMs, 40 * 60000);
    expect(r.byCategory.first.categoryName, 'Comedy');
    expect(r.byCategory.first.watchedMs, 30 * 60000);
    expect(r.topVideos.first.videoId, 'b');
    expect(r.topVideos.firstWhere((v) => v.videoId == 'a').plays, 1);
    expect(r.topVideos.firstWhere((v) => v.videoId == 'a').title, 'Ta');
    expect(r.sessionCount, 1);

    final mine = await reports.watchReport(days: 7, profileId: 'kid2').first;
    expect(mine.totalWatchedMs, 5 * 60000);
    expect(await reports.watchTodayTotal().first, const Duration(minutes: 10));
  });
}

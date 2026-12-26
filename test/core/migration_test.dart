import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/database/app_database.dart';

import 'generated_migrations/schema.dart';
import 'generated_migrations/schema_v1.dart' as v1;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('upgrade v1 -> v2 matches the v2 schema', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    await verifier.migrateAndValidate(db, 2);
    await db.close();
  });

  test('upgrade v1 -> v2 keeps data and moves history to profiles', () async {
    final schema = await verifier.schemaAt(1);
    final old = v1.DatabaseAtV1(schema.newConnection());
    await old.customStatement(
        "INSERT INTO categories (id, name, icon_name) VALUES ('animals', 'Animals', 'pets_rounded')");
    await old.customStatement(
        "INSERT INTO videos (id, title, source_url, source_type, category_id, download_status) "
        "VALUES ('v1', 'Jungle', 'https://example.com/j.mp4', 'direct_mp4', 'animals', 'completed')");
    await old.customStatement(
        "INSERT INTO playback_history (id, video_id, position_ms) VALUES ('v1_history', 'v1', 1234)");
    await old.customStatement(
        "INSERT INTO parent_settings_table (id, max_volume_percent) VALUES (1, 35)");
    await old.close();

    final db = AppDatabase(schema.newConnection());
    final video = await db.videoDao.getVideoById('v1');
    expect(video!.title, 'Jungle');
    expect(video.sourceKind, 'url');
    expect(video.mimeType, isNull);

    final history = await db.select(db.playbackHistory).getSingle();
    expect(history.id, 'default::v1');
    expect(history.profileId, 'default');
    expect(history.positionMs, BigInt.from(1234));

    final settings = await db.select(db.parentSettingsTable).getSingle();
    expect(settings.maxVolumePercent, 35);
    expect(settings.autoplayNext, isFalse);
    expect(settings.sessionPresetsJson, '[30]');

    final profiles = await db.select(db.childProfiles).get();
    expect(profiles.single.id, 'default');
    expect(profiles.single.isDefault, isTrue);
    expect(await db.select(db.downloadTasks).get(), isEmpty);
    await db.close();
  });
}

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';
import 'daos/video_dao.dart';
import 'daos/category_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Videos,
    Categories,
    PlaybackHistory,
    ParentSettingsTable,
    RecommendationMetrics,
    DownloadTasks,
    ChildProfiles,
    WatchEvents,
    KidsSessions,
  ],
  daos: [
    VideoDao,
    CategoryDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'kids_cartoon_hub_db');
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();

          // Seed default categories per D-05
          final defaultCategories = [
            CategoriesCompanion.insert(
              id: 'educational',
              name: 'Educational',
              iconName: 'school_rounded',
              sortOrder: const Value(1),
              isDefault: const Value(true),
            ),
            CategoriesCompanion.insert(
              id: 'animals',
              name: 'Animals',
              iconName: 'pets_rounded',
              sortOrder: const Value(2),
              isDefault: const Value(true),
            ),
            CategoriesCompanion.insert(
              id: 'adventure',
              name: 'Adventure',
              iconName: 'explore_rounded',
              sortOrder: const Value(3),
              isDefault: const Value(true),
            ),
            CategoriesCompanion.insert(
              id: 'comedy',
              name: 'Comedy',
              iconName: 'sentiment_very_satisfied_rounded',
              sortOrder: const Value(4),
              isDefault: const Value(true),
            ),
            CategoriesCompanion.insert(
              id: 'favorites',
              name: 'Favorites',
              iconName: 'favorite_rounded',
              sortOrder: const Value(5),
              isDefault: const Value(true),
            ),
          ];

          for (final category in defaultCategories) {
            await into(categories).insert(category);
          }

          // Seed initial default parent settings
          await into(parentSettingsTable).insert(
            ParentSettingsTableCompanion.insert(
              id: const Value(1),
              sessionDurationMinutes: const Value(60),
              maxVolumePercent: const Value(50),
              level2KioskEnabled: const Value(false),
              // Autoplay-next off by default (see docs/UX_RESEARCH.md).
              autoplayNext: const Value(false),
            ),
          );
          await _seedDefaultProfile();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(downloadTasks);
            await m.createTable(childProfiles);
            await m.createTable(watchEvents);
            await m.createTable(kidsSessions);
            await m.addColumn(videos, videos.sourceKind);
            await m.addColumn(videos, videos.mimeType);
            await m.addColumn(videos, videos.errorMessage);
            await m.addColumn(videos, videos.contentHash);
            await m.addColumn(playbackHistory, playbackHistory.profileId);
            await m.addColumn(parentSettingsTable, parentSettingsTable.autoplayNext);
            // Autoplay-next off by default (see docs/UX_RESEARCH.md).
            await customStatement(
                'UPDATE parent_settings_table SET autoplay_next = 0');
            await m.addColumn(
                parentSettingsTable, parentSettingsTable.sessionPresetsJson);
            await m.addColumn(parentSettingsTable, parentSettingsTable.scheduleJson);
            await m.addColumn(
                parentSettingsTable, parentSettingsTable.activeProfileId);
            await m.addColumn(parentSettingsTable, parentSettingsTable.keepScreenOn);
            // v1 history ids were '<videoId>_history'; v2 is per profile.
            await customStatement(
                "UPDATE playback_history SET id = 'default::' || video_id");
            // v1 recorded 'completed' for finished downloads; keep that value.
            await _seedDefaultProfile();
            // Ensure a settings row exists (older test DBs may lack it).
            await into(parentSettingsTable).insert(
                ParentSettingsTableCompanion.insert(id: const Value(1)),
                mode: InsertMode.insertOrIgnore);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _seedDefaultProfile() => into(childProfiles).insert(
        ChildProfilesCompanion.insert(
          id: 'default',
          name: 'My child',
          avatarKey: const Value('fox'),
          isDefault: const Value(true),
        ),
        mode: InsertMode.insertOrIgnore,
      );
}

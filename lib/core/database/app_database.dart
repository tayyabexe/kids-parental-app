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
  int get schemaVersion => 1;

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
            ),
          );
        },
      );
}

import 'package:drift/drift.dart';

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconName => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Videos extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get sourceUrl => text()();
  TextColumn get sourceType => text()();
  TextColumn get localFilePath => text().nullable()();
  TextColumn get thumbnailPath => text().nullable()();
  Int64Column get durationMs => int64().withDefault(Constant(BigInt.zero))();
  Int64Column get fileSizeBytes => int64().withDefault(Constant(BigInt.zero))();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get downloadStatus => text()();
  BoolColumn get isParentApproved => boolean().withDefault(const Constant(true))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get watchCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastWatchedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class PlaybackHistory extends Table {
  TextColumn get id => text()();
  TextColumn get videoId => text().references(Videos, #id)();
  Int64Column get positionMs => int64().withDefault(Constant(BigInt.zero))();
  Int64Column get durationMs => int64().withDefault(Constant(BigInt.zero))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class ParentSettingsTable extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get sessionDurationMinutes => integer().withDefault(const Constant(60))();
  IntColumn get maxVolumePercent => integer().withDefault(const Constant(50))();
  TextColumn get pinHint => text().nullable()();
  BoolColumn get level2KioskEnabled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class RecommendationMetrics extends Table {
  TextColumn get videoId => text().references(Videos, #id)();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get targetAgeGroup => text().withDefault(const Constant('all'))();
  RealColumn get completionPercentage => real().withDefault(const Constant(0.0))();
  IntColumn get viewFrequency => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {videoId};
}

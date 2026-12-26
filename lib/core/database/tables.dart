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

  // --- v2 ---
  /// 'url' (downloaded from a link) or 'device' (imported from the phone).
  TextColumn get sourceKind => text().withDefault(const Constant('url'))();
  TextColumn get mimeType => text().nullable()();
  TextColumn get errorMessage => text().nullable()();

  /// SHA-256 of the finished file, for duplicate detection (DOWN-05).
  TextColumn get contentHash => text().nullable()();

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

  // --- v2 ---
  /// Child profile this progress belongs to. Row id is `profileId::videoId`.
  TextColumn get profileId => text().withDefault(const Constant('default'))();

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

  // --- v2 ---
  BoolColumn get autoplayNext => boolean().withDefault(const Constant(true))();
  TextColumn get sessionPresetsJson => text().withDefault(const Constant('[30]'))();
  TextColumn get scheduleJson => text().withDefault(const Constant('{}'))();
  TextColumn get activeProfileId => text().withDefault(const Constant('default'))();
  BoolColumn get keepScreenOn => boolean().withDefault(const Constant(true))();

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

// ---------------------------------------------------------------------------
// v2 tables
// ---------------------------------------------------------------------------

/// Mirror of background download tasks (DATA-01, DOWN-02).
class DownloadTasks extends Table {
  /// background_downloader task id.
  TextColumn get id => text()();
  TextColumn get videoId => text()();
  TextColumn get url => text()();

  /// queued | downloading | paused | completed | failed | cancelled
  TextColumn get status => text()();
  IntColumn get bytesReceived => integer().withDefault(const Constant(0))();
  IntColumn get totalBytes => integer().nullable()();
  RealColumn get progress => real().withDefault(const Constant(0.0))();
  IntColumn get attempts => integer().withDefault(const Constant(1))();
  TextColumn get errorMessage => text().nullable()();

  /// Absolute target path of the file.
  TextColumn get filePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Child profiles (more than one is Premium).
@DataClassName('ChildProfileRow')
class ChildProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get avatarKey => text().withDefault(const Constant('fox'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// One chunk of real watch time (reports). Title/category are snapshots so
/// reports stay meaningful after a video is deleted.
class WatchEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get videoId => text()();
  TextColumn get profileId => text()();
  TextColumn get categoryId => text()();
  TextColumn get videoTitle => text()();
  DateTimeColumn get watchedAt => dateTime()();
  IntColumn get watchedMs => integer()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
}

/// Kids Mode sessions that were started (reports: session count).
class KidsSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get profileId => text()();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get plannedMinutes => integer()();
  DateTimeColumn get endedAt => dateTime().nullable()();
}

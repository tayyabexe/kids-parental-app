// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $VideosTable extends Videos with TableInfo<$VideosTable, Video> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VideosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<BigInt> durationMs = GeneratedColumn<BigInt>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
    defaultValue: Constant(BigInt.zero),
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<BigInt> fileSizeBytes = GeneratedColumn<BigInt>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
    defaultValue: Constant(BigInt.zero),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadStatusMeta = const VerificationMeta(
    'downloadStatus',
  );
  @override
  late final GeneratedColumn<String> downloadStatus = GeneratedColumn<String>(
    'download_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isParentApprovedMeta = const VerificationMeta(
    'isParentApproved',
  );
  @override
  late final GeneratedColumn<bool> isParentApproved = GeneratedColumn<bool>(
    'is_parent_approved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_parent_approved" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _watchCountMeta = const VerificationMeta(
    'watchCount',
  );
  @override
  late final GeneratedColumn<int> watchCount = GeneratedColumn<int>(
    'watch_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastWatchedAtMeta = const VerificationMeta(
    'lastWatchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastWatchedAt =
      GeneratedColumn<DateTime>(
        'last_watched_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    sourceUrl,
    sourceType,
    localFilePath,
    thumbnailPath,
    durationMs,
    fileSizeBytes,
    categoryId,
    downloadStatus,
    isParentApproved,
    isFavorite,
    watchCount,
    lastWatchedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'videos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Video> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('download_status')) {
      context.handle(
        _downloadStatusMeta,
        downloadStatus.isAcceptableOrUnknown(
          data['download_status']!,
          _downloadStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadStatusMeta);
    }
    if (data.containsKey('is_parent_approved')) {
      context.handle(
        _isParentApprovedMeta,
        isParentApproved.isAcceptableOrUnknown(
          data['is_parent_approved']!,
          _isParentApprovedMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('watch_count')) {
      context.handle(
        _watchCountMeta,
        watchCount.isAcceptableOrUnknown(data['watch_count']!, _watchCountMeta),
      );
    }
    if (data.containsKey('last_watched_at')) {
      context.handle(
        _lastWatchedAtMeta,
        lastWatchedAt.isAcceptableOrUnknown(
          data['last_watched_at']!,
          _lastWatchedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Video map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Video(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      ),
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}duration_ms'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      downloadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_status'],
      )!,
      isParentApproved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_parent_approved'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      watchCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}watch_count'],
      )!,
      lastWatchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_watched_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $VideosTable createAlias(String alias) {
    return $VideosTable(attachedDatabase, alias);
  }
}

class Video extends DataClass implements Insertable<Video> {
  final String id;
  final String title;
  final String sourceUrl;
  final String sourceType;
  final String? localFilePath;
  final String? thumbnailPath;
  final BigInt durationMs;
  final BigInt fileSizeBytes;
  final String categoryId;
  final String downloadStatus;
  final bool isParentApproved;
  final bool isFavorite;
  final int watchCount;
  final DateTime? lastWatchedAt;
  final DateTime createdAt;
  const Video({
    required this.id,
    required this.title,
    required this.sourceUrl,
    required this.sourceType,
    this.localFilePath,
    this.thumbnailPath,
    required this.durationMs,
    required this.fileSizeBytes,
    required this.categoryId,
    required this.downloadStatus,
    required this.isParentApproved,
    required this.isFavorite,
    required this.watchCount,
    this.lastWatchedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['source_url'] = Variable<String>(sourceUrl);
    map['source_type'] = Variable<String>(sourceType);
    if (!nullToAbsent || localFilePath != null) {
      map['local_file_path'] = Variable<String>(localFilePath);
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    map['duration_ms'] = Variable<BigInt>(durationMs);
    map['file_size_bytes'] = Variable<BigInt>(fileSizeBytes);
    map['category_id'] = Variable<String>(categoryId);
    map['download_status'] = Variable<String>(downloadStatus);
    map['is_parent_approved'] = Variable<bool>(isParentApproved);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['watch_count'] = Variable<int>(watchCount);
    if (!nullToAbsent || lastWatchedAt != null) {
      map['last_watched_at'] = Variable<DateTime>(lastWatchedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  VideosCompanion toCompanion(bool nullToAbsent) {
    return VideosCompanion(
      id: Value(id),
      title: Value(title),
      sourceUrl: Value(sourceUrl),
      sourceType: Value(sourceType),
      localFilePath: localFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localFilePath),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      durationMs: Value(durationMs),
      fileSizeBytes: Value(fileSizeBytes),
      categoryId: Value(categoryId),
      downloadStatus: Value(downloadStatus),
      isParentApproved: Value(isParentApproved),
      isFavorite: Value(isFavorite),
      watchCount: Value(watchCount),
      lastWatchedAt: lastWatchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastWatchedAt),
      createdAt: Value(createdAt),
    );
  }

  factory Video.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Video(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      localFilePath: serializer.fromJson<String?>(json['localFilePath']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      durationMs: serializer.fromJson<BigInt>(json['durationMs']),
      fileSizeBytes: serializer.fromJson<BigInt>(json['fileSizeBytes']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      downloadStatus: serializer.fromJson<String>(json['downloadStatus']),
      isParentApproved: serializer.fromJson<bool>(json['isParentApproved']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      watchCount: serializer.fromJson<int>(json['watchCount']),
      lastWatchedAt: serializer.fromJson<DateTime?>(json['lastWatchedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'sourceType': serializer.toJson<String>(sourceType),
      'localFilePath': serializer.toJson<String?>(localFilePath),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'durationMs': serializer.toJson<BigInt>(durationMs),
      'fileSizeBytes': serializer.toJson<BigInt>(fileSizeBytes),
      'categoryId': serializer.toJson<String>(categoryId),
      'downloadStatus': serializer.toJson<String>(downloadStatus),
      'isParentApproved': serializer.toJson<bool>(isParentApproved),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'watchCount': serializer.toJson<int>(watchCount),
      'lastWatchedAt': serializer.toJson<DateTime?>(lastWatchedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Video copyWith({
    String? id,
    String? title,
    String? sourceUrl,
    String? sourceType,
    Value<String?> localFilePath = const Value.absent(),
    Value<String?> thumbnailPath = const Value.absent(),
    BigInt? durationMs,
    BigInt? fileSizeBytes,
    String? categoryId,
    String? downloadStatus,
    bool? isParentApproved,
    bool? isFavorite,
    int? watchCount,
    Value<DateTime?> lastWatchedAt = const Value.absent(),
    DateTime? createdAt,
  }) => Video(
    id: id ?? this.id,
    title: title ?? this.title,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    sourceType: sourceType ?? this.sourceType,
    localFilePath: localFilePath.present
        ? localFilePath.value
        : this.localFilePath,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    durationMs: durationMs ?? this.durationMs,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    categoryId: categoryId ?? this.categoryId,
    downloadStatus: downloadStatus ?? this.downloadStatus,
    isParentApproved: isParentApproved ?? this.isParentApproved,
    isFavorite: isFavorite ?? this.isFavorite,
    watchCount: watchCount ?? this.watchCount,
    lastWatchedAt: lastWatchedAt.present
        ? lastWatchedAt.value
        : this.lastWatchedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  Video copyWithCompanion(VideosCompanion data) {
    return Video(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      downloadStatus: data.downloadStatus.present
          ? data.downloadStatus.value
          : this.downloadStatus,
      isParentApproved: data.isParentApproved.present
          ? data.isParentApproved.value
          : this.isParentApproved,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      watchCount: data.watchCount.present
          ? data.watchCount.value
          : this.watchCount,
      lastWatchedAt: data.lastWatchedAt.present
          ? data.lastWatchedAt.value
          : this.lastWatchedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Video(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceType: $sourceType, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('durationMs: $durationMs, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('categoryId: $categoryId, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('isParentApproved: $isParentApproved, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('watchCount: $watchCount, ')
          ..write('lastWatchedAt: $lastWatchedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    sourceUrl,
    sourceType,
    localFilePath,
    thumbnailPath,
    durationMs,
    fileSizeBytes,
    categoryId,
    downloadStatus,
    isParentApproved,
    isFavorite,
    watchCount,
    lastWatchedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Video &&
          other.id == this.id &&
          other.title == this.title &&
          other.sourceUrl == this.sourceUrl &&
          other.sourceType == this.sourceType &&
          other.localFilePath == this.localFilePath &&
          other.thumbnailPath == this.thumbnailPath &&
          other.durationMs == this.durationMs &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.categoryId == this.categoryId &&
          other.downloadStatus == this.downloadStatus &&
          other.isParentApproved == this.isParentApproved &&
          other.isFavorite == this.isFavorite &&
          other.watchCount == this.watchCount &&
          other.lastWatchedAt == this.lastWatchedAt &&
          other.createdAt == this.createdAt);
}

class VideosCompanion extends UpdateCompanion<Video> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> sourceUrl;
  final Value<String> sourceType;
  final Value<String?> localFilePath;
  final Value<String?> thumbnailPath;
  final Value<BigInt> durationMs;
  final Value<BigInt> fileSizeBytes;
  final Value<String> categoryId;
  final Value<String> downloadStatus;
  final Value<bool> isParentApproved;
  final Value<bool> isFavorite;
  final Value<int> watchCount;
  final Value<DateTime?> lastWatchedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const VideosCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.downloadStatus = const Value.absent(),
    this.isParentApproved = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.watchCount = const Value.absent(),
    this.lastWatchedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VideosCompanion.insert({
    required String id,
    required String title,
    required String sourceUrl,
    required String sourceType,
    this.localFilePath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    required String categoryId,
    required String downloadStatus,
    this.isParentApproved = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.watchCount = const Value.absent(),
    this.lastWatchedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       sourceUrl = Value(sourceUrl),
       sourceType = Value(sourceType),
       categoryId = Value(categoryId),
       downloadStatus = Value(downloadStatus);
  static Insertable<Video> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? sourceUrl,
    Expression<String>? sourceType,
    Expression<String>? localFilePath,
    Expression<String>? thumbnailPath,
    Expression<BigInt>? durationMs,
    Expression<BigInt>? fileSizeBytes,
    Expression<String>? categoryId,
    Expression<String>? downloadStatus,
    Expression<bool>? isParentApproved,
    Expression<bool>? isFavorite,
    Expression<int>? watchCount,
    Expression<DateTime>? lastWatchedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (sourceType != null) 'source_type': sourceType,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (durationMs != null) 'duration_ms': durationMs,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (categoryId != null) 'category_id': categoryId,
      if (downloadStatus != null) 'download_status': downloadStatus,
      if (isParentApproved != null) 'is_parent_approved': isParentApproved,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (watchCount != null) 'watch_count': watchCount,
      if (lastWatchedAt != null) 'last_watched_at': lastWatchedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VideosCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? sourceUrl,
    Value<String>? sourceType,
    Value<String?>? localFilePath,
    Value<String?>? thumbnailPath,
    Value<BigInt>? durationMs,
    Value<BigInt>? fileSizeBytes,
    Value<String>? categoryId,
    Value<String>? downloadStatus,
    Value<bool>? isParentApproved,
    Value<bool>? isFavorite,
    Value<int>? watchCount,
    Value<DateTime?>? lastWatchedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return VideosCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceType: sourceType ?? this.sourceType,
      localFilePath: localFilePath ?? this.localFilePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      durationMs: durationMs ?? this.durationMs,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      categoryId: categoryId ?? this.categoryId,
      downloadStatus: downloadStatus ?? this.downloadStatus,
      isParentApproved: isParentApproved ?? this.isParentApproved,
      isFavorite: isFavorite ?? this.isFavorite,
      watchCount: watchCount ?? this.watchCount,
      lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<BigInt>(durationMs.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<BigInt>(fileSizeBytes.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (downloadStatus.present) {
      map['download_status'] = Variable<String>(downloadStatus.value);
    }
    if (isParentApproved.present) {
      map['is_parent_approved'] = Variable<bool>(isParentApproved.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (watchCount.present) {
      map['watch_count'] = Variable<int>(watchCount.value);
    }
    if (lastWatchedAt.present) {
      map['last_watched_at'] = Variable<DateTime>(lastWatchedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VideosCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceType: $sourceType, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('durationMs: $durationMs, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('categoryId: $categoryId, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('isParentApproved: $isParentApproved, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('watchCount: $watchCount, ')
          ..write('lastWatchedAt: $lastWatchedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconNameMeta = const VerificationMeta(
    'iconName',
  );
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
    'icon_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    iconName,
    sortOrder,
    isDefault,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon_name')) {
      context.handle(
        _iconNameMeta,
        iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta),
      );
    } else if (isInserting) {
      context.missing(_iconNameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iconName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String name;
  final String iconName;
  final int sortOrder;
  final bool isDefault;
  const Category({
    required this.id,
    required this.name,
    required this.iconName,
    required this.sortOrder,
    required this.isDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon_name'] = Variable<String>(iconName);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      iconName: Value(iconName),
      sortOrder: Value(sortOrder),
      isDefault: Value(isDefault),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconName: serializer.fromJson<String>(json['iconName']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconName': serializer.toJson<String>(iconName),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? iconName,
    int? sortOrder,
    bool? isDefault,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    iconName: iconName ?? this.iconName,
    sortOrder: sortOrder ?? this.sortOrder,
    isDefault: isDefault ?? this.isDefault,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconName: $iconName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, iconName, sortOrder, isDefault);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconName == this.iconName &&
          other.sortOrder == this.sortOrder &&
          other.isDefault == this.isDefault);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> iconName;
  final Value<int> sortOrder;
  final Value<bool> isDefault;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconName = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required String iconName,
    this.sortOrder = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iconName = Value(iconName);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconName,
    Expression<int>? sortOrder,
    Expression<bool>? isDefault,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconName != null) 'icon_name': iconName,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isDefault != null) 'is_default': isDefault,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? iconName,
    Value<int>? sortOrder,
    Value<bool>? isDefault,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      sortOrder: sortOrder ?? this.sortOrder,
      isDefault: isDefault ?? this.isDefault,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconName: $iconName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isDefault: $isDefault, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaybackHistoryTable extends PlaybackHistory
    with TableInfo<$PlaybackHistoryTable, PlaybackHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaybackHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMsMeta = const VerificationMeta(
    'positionMs',
  );
  @override
  late final GeneratedColumn<BigInt> positionMs = GeneratedColumn<BigInt>(
    'position_ms',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
    defaultValue: Constant(BigInt.zero),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<BigInt> durationMs = GeneratedColumn<BigInt>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
    defaultValue: Constant(BigInt.zero),
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    videoId,
    positionMs,
    durationMs,
    completed,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playback_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaybackHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('position_ms')) {
      context.handle(
        _positionMsMeta,
        positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaybackHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaybackHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      positionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}position_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}duration_ms'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlaybackHistoryTable createAlias(String alias) {
    return $PlaybackHistoryTable(attachedDatabase, alias);
  }
}

class PlaybackHistoryData extends DataClass
    implements Insertable<PlaybackHistoryData> {
  final String id;
  final String videoId;
  final BigInt positionMs;
  final BigInt durationMs;
  final bool completed;
  final DateTime updatedAt;
  const PlaybackHistoryData({
    required this.id,
    required this.videoId,
    required this.positionMs,
    required this.durationMs,
    required this.completed,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['video_id'] = Variable<String>(videoId);
    map['position_ms'] = Variable<BigInt>(positionMs);
    map['duration_ms'] = Variable<BigInt>(durationMs);
    map['completed'] = Variable<bool>(completed);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlaybackHistoryCompanion toCompanion(bool nullToAbsent) {
    return PlaybackHistoryCompanion(
      id: Value(id),
      videoId: Value(videoId),
      positionMs: Value(positionMs),
      durationMs: Value(durationMs),
      completed: Value(completed),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlaybackHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaybackHistoryData(
      id: serializer.fromJson<String>(json['id']),
      videoId: serializer.fromJson<String>(json['videoId']),
      positionMs: serializer.fromJson<BigInt>(json['positionMs']),
      durationMs: serializer.fromJson<BigInt>(json['durationMs']),
      completed: serializer.fromJson<bool>(json['completed']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'videoId': serializer.toJson<String>(videoId),
      'positionMs': serializer.toJson<BigInt>(positionMs),
      'durationMs': serializer.toJson<BigInt>(durationMs),
      'completed': serializer.toJson<bool>(completed),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlaybackHistoryData copyWith({
    String? id,
    String? videoId,
    BigInt? positionMs,
    BigInt? durationMs,
    bool? completed,
    DateTime? updatedAt,
  }) => PlaybackHistoryData(
    id: id ?? this.id,
    videoId: videoId ?? this.videoId,
    positionMs: positionMs ?? this.positionMs,
    durationMs: durationMs ?? this.durationMs,
    completed: completed ?? this.completed,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlaybackHistoryData copyWithCompanion(PlaybackHistoryCompanion data) {
    return PlaybackHistoryData(
      id: data.id.present ? data.id.value : this.id,
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      positionMs: data.positionMs.present
          ? data.positionMs.value
          : this.positionMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      completed: data.completed.present ? data.completed.value : this.completed,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackHistoryData(')
          ..write('id: $id, ')
          ..write('videoId: $videoId, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, videoId, positionMs, durationMs, completed, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackHistoryData &&
          other.id == this.id &&
          other.videoId == this.videoId &&
          other.positionMs == this.positionMs &&
          other.durationMs == this.durationMs &&
          other.completed == this.completed &&
          other.updatedAt == this.updatedAt);
}

class PlaybackHistoryCompanion extends UpdateCompanion<PlaybackHistoryData> {
  final Value<String> id;
  final Value<String> videoId;
  final Value<BigInt> positionMs;
  final Value<BigInt> durationMs;
  final Value<bool> completed;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PlaybackHistoryCompanion({
    this.id = const Value.absent(),
    this.videoId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaybackHistoryCompanion.insert({
    required String id,
    required String videoId,
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       videoId = Value(videoId);
  static Insertable<PlaybackHistoryData> custom({
    Expression<String>? id,
    Expression<String>? videoId,
    Expression<BigInt>? positionMs,
    Expression<BigInt>? durationMs,
    Expression<bool>? completed,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (videoId != null) 'video_id': videoId,
      if (positionMs != null) 'position_ms': positionMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (completed != null) 'completed': completed,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaybackHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? videoId,
    Value<BigInt>? positionMs,
    Value<BigInt>? durationMs,
    Value<bool>? completed,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlaybackHistoryCompanion(
      id: id ?? this.id,
      videoId: videoId ?? this.videoId,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<BigInt>(positionMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<BigInt>(durationMs.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackHistoryCompanion(')
          ..write('id: $id, ')
          ..write('videoId: $videoId, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParentSettingsTableTable extends ParentSettingsTable
    with TableInfo<$ParentSettingsTableTable, ParentSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParentSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _sessionDurationMinutesMeta =
      const VerificationMeta('sessionDurationMinutes');
  @override
  late final GeneratedColumn<int> sessionDurationMinutes = GeneratedColumn<int>(
    'session_duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _maxVolumePercentMeta = const VerificationMeta(
    'maxVolumePercent',
  );
  @override
  late final GeneratedColumn<int> maxVolumePercent = GeneratedColumn<int>(
    'max_volume_percent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(50),
  );
  static const VerificationMeta _pinHintMeta = const VerificationMeta(
    'pinHint',
  );
  @override
  late final GeneratedColumn<String> pinHint = GeneratedColumn<String>(
    'pin_hint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _level2KioskEnabledMeta =
      const VerificationMeta('level2KioskEnabled');
  @override
  late final GeneratedColumn<bool> level2KioskEnabled = GeneratedColumn<bool>(
    'level2_kiosk_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("level2_kiosk_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionDurationMinutes,
    maxVolumePercent,
    pinHint,
    level2KioskEnabled,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parent_settings_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParentSettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_duration_minutes')) {
      context.handle(
        _sessionDurationMinutesMeta,
        sessionDurationMinutes.isAcceptableOrUnknown(
          data['session_duration_minutes']!,
          _sessionDurationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('max_volume_percent')) {
      context.handle(
        _maxVolumePercentMeta,
        maxVolumePercent.isAcceptableOrUnknown(
          data['max_volume_percent']!,
          _maxVolumePercentMeta,
        ),
      );
    }
    if (data.containsKey('pin_hint')) {
      context.handle(
        _pinHintMeta,
        pinHint.isAcceptableOrUnknown(data['pin_hint']!, _pinHintMeta),
      );
    }
    if (data.containsKey('level2_kiosk_enabled')) {
      context.handle(
        _level2KioskEnabledMeta,
        level2KioskEnabled.isAcceptableOrUnknown(
          data['level2_kiosk_enabled']!,
          _level2KioskEnabledMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ParentSettingsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParentSettingsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_duration_minutes'],
      )!,
      maxVolumePercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_volume_percent'],
      )!,
      pinHint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hint'],
      ),
      level2KioskEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}level2_kiosk_enabled'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ParentSettingsTableTable createAlias(String alias) {
    return $ParentSettingsTableTable(attachedDatabase, alias);
  }
}

class ParentSettingsTableData extends DataClass
    implements Insertable<ParentSettingsTableData> {
  final int id;
  final int sessionDurationMinutes;
  final int maxVolumePercent;
  final String? pinHint;
  final bool level2KioskEnabled;
  final DateTime updatedAt;
  const ParentSettingsTableData({
    required this.id,
    required this.sessionDurationMinutes,
    required this.maxVolumePercent,
    this.pinHint,
    required this.level2KioskEnabled,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_duration_minutes'] = Variable<int>(sessionDurationMinutes);
    map['max_volume_percent'] = Variable<int>(maxVolumePercent);
    if (!nullToAbsent || pinHint != null) {
      map['pin_hint'] = Variable<String>(pinHint);
    }
    map['level2_kiosk_enabled'] = Variable<bool>(level2KioskEnabled);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ParentSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return ParentSettingsTableCompanion(
      id: Value(id),
      sessionDurationMinutes: Value(sessionDurationMinutes),
      maxVolumePercent: Value(maxVolumePercent),
      pinHint: pinHint == null && nullToAbsent
          ? const Value.absent()
          : Value(pinHint),
      level2KioskEnabled: Value(level2KioskEnabled),
      updatedAt: Value(updatedAt),
    );
  }

  factory ParentSettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParentSettingsTableData(
      id: serializer.fromJson<int>(json['id']),
      sessionDurationMinutes: serializer.fromJson<int>(
        json['sessionDurationMinutes'],
      ),
      maxVolumePercent: serializer.fromJson<int>(json['maxVolumePercent']),
      pinHint: serializer.fromJson<String?>(json['pinHint']),
      level2KioskEnabled: serializer.fromJson<bool>(json['level2KioskEnabled']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionDurationMinutes': serializer.toJson<int>(sessionDurationMinutes),
      'maxVolumePercent': serializer.toJson<int>(maxVolumePercent),
      'pinHint': serializer.toJson<String?>(pinHint),
      'level2KioskEnabled': serializer.toJson<bool>(level2KioskEnabled),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ParentSettingsTableData copyWith({
    int? id,
    int? sessionDurationMinutes,
    int? maxVolumePercent,
    Value<String?> pinHint = const Value.absent(),
    bool? level2KioskEnabled,
    DateTime? updatedAt,
  }) => ParentSettingsTableData(
    id: id ?? this.id,
    sessionDurationMinutes:
        sessionDurationMinutes ?? this.sessionDurationMinutes,
    maxVolumePercent: maxVolumePercent ?? this.maxVolumePercent,
    pinHint: pinHint.present ? pinHint.value : this.pinHint,
    level2KioskEnabled: level2KioskEnabled ?? this.level2KioskEnabled,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ParentSettingsTableData copyWithCompanion(ParentSettingsTableCompanion data) {
    return ParentSettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      sessionDurationMinutes: data.sessionDurationMinutes.present
          ? data.sessionDurationMinutes.value
          : this.sessionDurationMinutes,
      maxVolumePercent: data.maxVolumePercent.present
          ? data.maxVolumePercent.value
          : this.maxVolumePercent,
      pinHint: data.pinHint.present ? data.pinHint.value : this.pinHint,
      level2KioskEnabled: data.level2KioskEnabled.present
          ? data.level2KioskEnabled.value
          : this.level2KioskEnabled,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParentSettingsTableData(')
          ..write('id: $id, ')
          ..write('sessionDurationMinutes: $sessionDurationMinutes, ')
          ..write('maxVolumePercent: $maxVolumePercent, ')
          ..write('pinHint: $pinHint, ')
          ..write('level2KioskEnabled: $level2KioskEnabled, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionDurationMinutes,
    maxVolumePercent,
    pinHint,
    level2KioskEnabled,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParentSettingsTableData &&
          other.id == this.id &&
          other.sessionDurationMinutes == this.sessionDurationMinutes &&
          other.maxVolumePercent == this.maxVolumePercent &&
          other.pinHint == this.pinHint &&
          other.level2KioskEnabled == this.level2KioskEnabled &&
          other.updatedAt == this.updatedAt);
}

class ParentSettingsTableCompanion
    extends UpdateCompanion<ParentSettingsTableData> {
  final Value<int> id;
  final Value<int> sessionDurationMinutes;
  final Value<int> maxVolumePercent;
  final Value<String?> pinHint;
  final Value<bool> level2KioskEnabled;
  final Value<DateTime> updatedAt;
  const ParentSettingsTableCompanion({
    this.id = const Value.absent(),
    this.sessionDurationMinutes = const Value.absent(),
    this.maxVolumePercent = const Value.absent(),
    this.pinHint = const Value.absent(),
    this.level2KioskEnabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ParentSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.sessionDurationMinutes = const Value.absent(),
    this.maxVolumePercent = const Value.absent(),
    this.pinHint = const Value.absent(),
    this.level2KioskEnabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<ParentSettingsTableData> custom({
    Expression<int>? id,
    Expression<int>? sessionDurationMinutes,
    Expression<int>? maxVolumePercent,
    Expression<String>? pinHint,
    Expression<bool>? level2KioskEnabled,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionDurationMinutes != null)
        'session_duration_minutes': sessionDurationMinutes,
      if (maxVolumePercent != null) 'max_volume_percent': maxVolumePercent,
      if (pinHint != null) 'pin_hint': pinHint,
      if (level2KioskEnabled != null)
        'level2_kiosk_enabled': level2KioskEnabled,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ParentSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionDurationMinutes,
    Value<int>? maxVolumePercent,
    Value<String?>? pinHint,
    Value<bool>? level2KioskEnabled,
    Value<DateTime>? updatedAt,
  }) {
    return ParentSettingsTableCompanion(
      id: id ?? this.id,
      sessionDurationMinutes:
          sessionDurationMinutes ?? this.sessionDurationMinutes,
      maxVolumePercent: maxVolumePercent ?? this.maxVolumePercent,
      pinHint: pinHint ?? this.pinHint,
      level2KioskEnabled: level2KioskEnabled ?? this.level2KioskEnabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionDurationMinutes.present) {
      map['session_duration_minutes'] = Variable<int>(
        sessionDurationMinutes.value,
      );
    }
    if (maxVolumePercent.present) {
      map['max_volume_percent'] = Variable<int>(maxVolumePercent.value);
    }
    if (pinHint.present) {
      map['pin_hint'] = Variable<String>(pinHint.value);
    }
    if (level2KioskEnabled.present) {
      map['level2_kiosk_enabled'] = Variable<bool>(level2KioskEnabled.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParentSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('sessionDurationMinutes: $sessionDurationMinutes, ')
          ..write('maxVolumePercent: $maxVolumePercent, ')
          ..write('pinHint: $pinHint, ')
          ..write('level2KioskEnabled: $level2KioskEnabled, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RecommendationMetricsTable extends RecommendationMetrics
    with TableInfo<$RecommendationMetricsTable, RecommendationMetric> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecommendationMetricsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _targetAgeGroupMeta = const VerificationMeta(
    'targetAgeGroup',
  );
  @override
  late final GeneratedColumn<String> targetAgeGroup = GeneratedColumn<String>(
    'target_age_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('all'),
  );
  static const VerificationMeta _completionPercentageMeta =
      const VerificationMeta('completionPercentage');
  @override
  late final GeneratedColumn<double> completionPercentage =
      GeneratedColumn<double>(
        'completion_percentage',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _viewFrequencyMeta = const VerificationMeta(
    'viewFrequency',
  );
  @override
  late final GeneratedColumn<int> viewFrequency = GeneratedColumn<int>(
    'view_frequency',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    videoId,
    tagsJson,
    targetAgeGroup,
    completionPercentage,
    viewFrequency,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recommendation_metrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecommendationMetric> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('target_age_group')) {
      context.handle(
        _targetAgeGroupMeta,
        targetAgeGroup.isAcceptableOrUnknown(
          data['target_age_group']!,
          _targetAgeGroupMeta,
        ),
      );
    }
    if (data.containsKey('completion_percentage')) {
      context.handle(
        _completionPercentageMeta,
        completionPercentage.isAcceptableOrUnknown(
          data['completion_percentage']!,
          _completionPercentageMeta,
        ),
      );
    }
    if (data.containsKey('view_frequency')) {
      context.handle(
        _viewFrequencyMeta,
        viewFrequency.isAcceptableOrUnknown(
          data['view_frequency']!,
          _viewFrequencyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {videoId};
  @override
  RecommendationMetric map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecommendationMetric(
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      targetAgeGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_age_group'],
      )!,
      completionPercentage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}completion_percentage'],
      )!,
      viewFrequency: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}view_frequency'],
      )!,
    );
  }

  @override
  $RecommendationMetricsTable createAlias(String alias) {
    return $RecommendationMetricsTable(attachedDatabase, alias);
  }
}

class RecommendationMetric extends DataClass
    implements Insertable<RecommendationMetric> {
  final String videoId;
  final String tagsJson;
  final String targetAgeGroup;
  final double completionPercentage;
  final int viewFrequency;
  const RecommendationMetric({
    required this.videoId,
    required this.tagsJson,
    required this.targetAgeGroup,
    required this.completionPercentage,
    required this.viewFrequency,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['video_id'] = Variable<String>(videoId);
    map['tags_json'] = Variable<String>(tagsJson);
    map['target_age_group'] = Variable<String>(targetAgeGroup);
    map['completion_percentage'] = Variable<double>(completionPercentage);
    map['view_frequency'] = Variable<int>(viewFrequency);
    return map;
  }

  RecommendationMetricsCompanion toCompanion(bool nullToAbsent) {
    return RecommendationMetricsCompanion(
      videoId: Value(videoId),
      tagsJson: Value(tagsJson),
      targetAgeGroup: Value(targetAgeGroup),
      completionPercentage: Value(completionPercentage),
      viewFrequency: Value(viewFrequency),
    );
  }

  factory RecommendationMetric.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecommendationMetric(
      videoId: serializer.fromJson<String>(json['videoId']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      targetAgeGroup: serializer.fromJson<String>(json['targetAgeGroup']),
      completionPercentage: serializer.fromJson<double>(
        json['completionPercentage'],
      ),
      viewFrequency: serializer.fromJson<int>(json['viewFrequency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'videoId': serializer.toJson<String>(videoId),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'targetAgeGroup': serializer.toJson<String>(targetAgeGroup),
      'completionPercentage': serializer.toJson<double>(completionPercentage),
      'viewFrequency': serializer.toJson<int>(viewFrequency),
    };
  }

  RecommendationMetric copyWith({
    String? videoId,
    String? tagsJson,
    String? targetAgeGroup,
    double? completionPercentage,
    int? viewFrequency,
  }) => RecommendationMetric(
    videoId: videoId ?? this.videoId,
    tagsJson: tagsJson ?? this.tagsJson,
    targetAgeGroup: targetAgeGroup ?? this.targetAgeGroup,
    completionPercentage: completionPercentage ?? this.completionPercentage,
    viewFrequency: viewFrequency ?? this.viewFrequency,
  );
  RecommendationMetric copyWithCompanion(RecommendationMetricsCompanion data) {
    return RecommendationMetric(
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      targetAgeGroup: data.targetAgeGroup.present
          ? data.targetAgeGroup.value
          : this.targetAgeGroup,
      completionPercentage: data.completionPercentage.present
          ? data.completionPercentage.value
          : this.completionPercentage,
      viewFrequency: data.viewFrequency.present
          ? data.viewFrequency.value
          : this.viewFrequency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationMetric(')
          ..write('videoId: $videoId, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('targetAgeGroup: $targetAgeGroup, ')
          ..write('completionPercentage: $completionPercentage, ')
          ..write('viewFrequency: $viewFrequency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    videoId,
    tagsJson,
    targetAgeGroup,
    completionPercentage,
    viewFrequency,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecommendationMetric &&
          other.videoId == this.videoId &&
          other.tagsJson == this.tagsJson &&
          other.targetAgeGroup == this.targetAgeGroup &&
          other.completionPercentage == this.completionPercentage &&
          other.viewFrequency == this.viewFrequency);
}

class RecommendationMetricsCompanion
    extends UpdateCompanion<RecommendationMetric> {
  final Value<String> videoId;
  final Value<String> tagsJson;
  final Value<String> targetAgeGroup;
  final Value<double> completionPercentage;
  final Value<int> viewFrequency;
  final Value<int> rowid;
  const RecommendationMetricsCompanion({
    this.videoId = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.targetAgeGroup = const Value.absent(),
    this.completionPercentage = const Value.absent(),
    this.viewFrequency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecommendationMetricsCompanion.insert({
    required String videoId,
    this.tagsJson = const Value.absent(),
    this.targetAgeGroup = const Value.absent(),
    this.completionPercentage = const Value.absent(),
    this.viewFrequency = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : videoId = Value(videoId);
  static Insertable<RecommendationMetric> custom({
    Expression<String>? videoId,
    Expression<String>? tagsJson,
    Expression<String>? targetAgeGroup,
    Expression<double>? completionPercentage,
    Expression<int>? viewFrequency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (videoId != null) 'video_id': videoId,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (targetAgeGroup != null) 'target_age_group': targetAgeGroup,
      if (completionPercentage != null)
        'completion_percentage': completionPercentage,
      if (viewFrequency != null) 'view_frequency': viewFrequency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecommendationMetricsCompanion copyWith({
    Value<String>? videoId,
    Value<String>? tagsJson,
    Value<String>? targetAgeGroup,
    Value<double>? completionPercentage,
    Value<int>? viewFrequency,
    Value<int>? rowid,
  }) {
    return RecommendationMetricsCompanion(
      videoId: videoId ?? this.videoId,
      tagsJson: tagsJson ?? this.tagsJson,
      targetAgeGroup: targetAgeGroup ?? this.targetAgeGroup,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      viewFrequency: viewFrequency ?? this.viewFrequency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (targetAgeGroup.present) {
      map['target_age_group'] = Variable<String>(targetAgeGroup.value);
    }
    if (completionPercentage.present) {
      map['completion_percentage'] = Variable<double>(
        completionPercentage.value,
      );
    }
    if (viewFrequency.present) {
      map['view_frequency'] = Variable<int>(viewFrequency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationMetricsCompanion(')
          ..write('videoId: $videoId, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('targetAgeGroup: $targetAgeGroup, ')
          ..write('completionPercentage: $completionPercentage, ')
          ..write('viewFrequency: $viewFrequency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VideosTable videos = $VideosTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $PlaybackHistoryTable playbackHistory = $PlaybackHistoryTable(
    this,
  );
  late final $ParentSettingsTableTable parentSettingsTable =
      $ParentSettingsTableTable(this);
  late final $RecommendationMetricsTable recommendationMetrics =
      $RecommendationMetricsTable(this);
  late final VideoDao videoDao = VideoDao(this as AppDatabase);
  late final CategoryDao categoryDao = CategoryDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    videos,
    categories,
    playbackHistory,
    parentSettingsTable,
    recommendationMetrics,
  ];
}

typedef $$VideosTableCreateCompanionBuilder =
    VideosCompanion Function({
      required String id,
      required String title,
      required String sourceUrl,
      required String sourceType,
      Value<String?> localFilePath,
      Value<String?> thumbnailPath,
      Value<BigInt> durationMs,
      Value<BigInt> fileSizeBytes,
      required String categoryId,
      required String downloadStatus,
      Value<bool> isParentApproved,
      Value<bool> isFavorite,
      Value<int> watchCount,
      Value<DateTime?> lastWatchedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$VideosTableUpdateCompanionBuilder =
    VideosCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> sourceUrl,
      Value<String> sourceType,
      Value<String?> localFilePath,
      Value<String?> thumbnailPath,
      Value<BigInt> durationMs,
      Value<BigInt> fileSizeBytes,
      Value<String> categoryId,
      Value<String> downloadStatus,
      Value<bool> isParentApproved,
      Value<bool> isFavorite,
      Value<int> watchCount,
      Value<DateTime?> lastWatchedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$VideosTableFilterComposer
    extends Composer<_$AppDatabase, $VideosTable> {
  $$VideosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isParentApproved => $composableBuilder(
    column: $table.isParentApproved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get watchCount => $composableBuilder(
    column: $table.watchCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VideosTableOrderingComposer
    extends Composer<_$AppDatabase, $VideosTable> {
  $$VideosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isParentApproved => $composableBuilder(
    column: $table.isParentApproved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get watchCount => $composableBuilder(
    column: $table.watchCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VideosTableAnnotationComposer
    extends Composer<_$AppDatabase, $VideosTable> {
  $$VideosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<BigInt> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<BigInt> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isParentApproved => $composableBuilder(
    column: $table.isParentApproved,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get watchCount => $composableBuilder(
    column: $table.watchCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$VideosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VideosTable,
          Video,
          $$VideosTableFilterComposer,
          $$VideosTableOrderingComposer,
          $$VideosTableAnnotationComposer,
          $$VideosTableCreateCompanionBuilder,
          $$VideosTableUpdateCompanionBuilder,
          (Video, BaseReferences<_$AppDatabase, $VideosTable, Video>),
          Video,
          PrefetchHooks Function()
        > {
  $$VideosTableTableManager(_$AppDatabase db, $VideosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VideosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VideosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VideosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<BigInt> durationMs = const Value.absent(),
                Value<BigInt> fileSizeBytes = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> downloadStatus = const Value.absent(),
                Value<bool> isParentApproved = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> watchCount = const Value.absent(),
                Value<DateTime?> lastWatchedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VideosCompanion(
                id: id,
                title: title,
                sourceUrl: sourceUrl,
                sourceType: sourceType,
                localFilePath: localFilePath,
                thumbnailPath: thumbnailPath,
                durationMs: durationMs,
                fileSizeBytes: fileSizeBytes,
                categoryId: categoryId,
                downloadStatus: downloadStatus,
                isParentApproved: isParentApproved,
                isFavorite: isFavorite,
                watchCount: watchCount,
                lastWatchedAt: lastWatchedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String sourceUrl,
                required String sourceType,
                Value<String?> localFilePath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<BigInt> durationMs = const Value.absent(),
                Value<BigInt> fileSizeBytes = const Value.absent(),
                required String categoryId,
                required String downloadStatus,
                Value<bool> isParentApproved = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> watchCount = const Value.absent(),
                Value<DateTime?> lastWatchedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VideosCompanion.insert(
                id: id,
                title: title,
                sourceUrl: sourceUrl,
                sourceType: sourceType,
                localFilePath: localFilePath,
                thumbnailPath: thumbnailPath,
                durationMs: durationMs,
                fileSizeBytes: fileSizeBytes,
                categoryId: categoryId,
                downloadStatus: downloadStatus,
                isParentApproved: isParentApproved,
                isFavorite: isFavorite,
                watchCount: watchCount,
                lastWatchedAt: lastWatchedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VideosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VideosTable,
      Video,
      $$VideosTableFilterComposer,
      $$VideosTableOrderingComposer,
      $$VideosTableAnnotationComposer,
      $$VideosTableCreateCompanionBuilder,
      $$VideosTableUpdateCompanionBuilder,
      (Video, BaseReferences<_$AppDatabase, $VideosTable, Video>),
      Video,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      required String name,
      required String iconName,
      Value<int> sortOrder,
      Value<bool> isDefault,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> iconName,
      Value<int> sortOrder,
      Value<bool> isDefault,
      Value<int> rowid,
    });

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> iconName = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                iconName: iconName,
                sortOrder: sortOrder,
                isDefault: isDefault,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String iconName,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                iconName: iconName,
                sortOrder: sortOrder,
                isDefault: isDefault,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$PlaybackHistoryTableCreateCompanionBuilder =
    PlaybackHistoryCompanion Function({
      required String id,
      required String videoId,
      Value<BigInt> positionMs,
      Value<BigInt> durationMs,
      Value<bool> completed,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$PlaybackHistoryTableUpdateCompanionBuilder =
    PlaybackHistoryCompanion Function({
      Value<String> id,
      Value<String> videoId,
      Value<BigInt> positionMs,
      Value<BigInt> durationMs,
      Value<bool> completed,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PlaybackHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $PlaybackHistoryTable> {
  $$PlaybackHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlaybackHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaybackHistoryTable> {
  $$PlaybackHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaybackHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaybackHistoryTable> {
  $$PlaybackHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<BigInt> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => column,
  );

  GeneratedColumn<BigInt> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlaybackHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaybackHistoryTable,
          PlaybackHistoryData,
          $$PlaybackHistoryTableFilterComposer,
          $$PlaybackHistoryTableOrderingComposer,
          $$PlaybackHistoryTableAnnotationComposer,
          $$PlaybackHistoryTableCreateCompanionBuilder,
          $$PlaybackHistoryTableUpdateCompanionBuilder,
          (
            PlaybackHistoryData,
            BaseReferences<
              _$AppDatabase,
              $PlaybackHistoryTable,
              PlaybackHistoryData
            >,
          ),
          PlaybackHistoryData,
          PrefetchHooks Function()
        > {
  $$PlaybackHistoryTableTableManager(
    _$AppDatabase db,
    $PlaybackHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaybackHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaybackHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaybackHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> videoId = const Value.absent(),
                Value<BigInt> positionMs = const Value.absent(),
                Value<BigInt> durationMs = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackHistoryCompanion(
                id: id,
                videoId: videoId,
                positionMs: positionMs,
                durationMs: durationMs,
                completed: completed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String videoId,
                Value<BigInt> positionMs = const Value.absent(),
                Value<BigInt> durationMs = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackHistoryCompanion.insert(
                id: id,
                videoId: videoId,
                positionMs: positionMs,
                durationMs: durationMs,
                completed: completed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaybackHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaybackHistoryTable,
      PlaybackHistoryData,
      $$PlaybackHistoryTableFilterComposer,
      $$PlaybackHistoryTableOrderingComposer,
      $$PlaybackHistoryTableAnnotationComposer,
      $$PlaybackHistoryTableCreateCompanionBuilder,
      $$PlaybackHistoryTableUpdateCompanionBuilder,
      (
        PlaybackHistoryData,
        BaseReferences<
          _$AppDatabase,
          $PlaybackHistoryTable,
          PlaybackHistoryData
        >,
      ),
      PlaybackHistoryData,
      PrefetchHooks Function()
    >;
typedef $$ParentSettingsTableTableCreateCompanionBuilder =
    ParentSettingsTableCompanion Function({
      Value<int> id,
      Value<int> sessionDurationMinutes,
      Value<int> maxVolumePercent,
      Value<String?> pinHint,
      Value<bool> level2KioskEnabled,
      Value<DateTime> updatedAt,
    });
typedef $$ParentSettingsTableTableUpdateCompanionBuilder =
    ParentSettingsTableCompanion Function({
      Value<int> id,
      Value<int> sessionDurationMinutes,
      Value<int> maxVolumePercent,
      Value<String?> pinHint,
      Value<bool> level2KioskEnabled,
      Value<DateTime> updatedAt,
    });

class $$ParentSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ParentSettingsTableTable> {
  $$ParentSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionDurationMinutes => $composableBuilder(
    column: $table.sessionDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxVolumePercent => $composableBuilder(
    column: $table.maxVolumePercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHint => $composableBuilder(
    column: $table.pinHint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get level2KioskEnabled => $composableBuilder(
    column: $table.level2KioskEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ParentSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ParentSettingsTableTable> {
  $$ParentSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionDurationMinutes => $composableBuilder(
    column: $table.sessionDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxVolumePercent => $composableBuilder(
    column: $table.maxVolumePercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHint => $composableBuilder(
    column: $table.pinHint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get level2KioskEnabled => $composableBuilder(
    column: $table.level2KioskEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParentSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParentSettingsTableTable> {
  $$ParentSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sessionDurationMinutes => $composableBuilder(
    column: $table.sessionDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxVolumePercent => $composableBuilder(
    column: $table.maxVolumePercent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pinHint =>
      $composableBuilder(column: $table.pinHint, builder: (column) => column);

  GeneratedColumn<bool> get level2KioskEnabled => $composableBuilder(
    column: $table.level2KioskEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ParentSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParentSettingsTableTable,
          ParentSettingsTableData,
          $$ParentSettingsTableTableFilterComposer,
          $$ParentSettingsTableTableOrderingComposer,
          $$ParentSettingsTableTableAnnotationComposer,
          $$ParentSettingsTableTableCreateCompanionBuilder,
          $$ParentSettingsTableTableUpdateCompanionBuilder,
          (
            ParentSettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $ParentSettingsTableTable,
              ParentSettingsTableData
            >,
          ),
          ParentSettingsTableData,
          PrefetchHooks Function()
        > {
  $$ParentSettingsTableTableTableManager(
    _$AppDatabase db,
    $ParentSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParentSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParentSettingsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ParentSettingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionDurationMinutes = const Value.absent(),
                Value<int> maxVolumePercent = const Value.absent(),
                Value<String?> pinHint = const Value.absent(),
                Value<bool> level2KioskEnabled = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ParentSettingsTableCompanion(
                id: id,
                sessionDurationMinutes: sessionDurationMinutes,
                maxVolumePercent: maxVolumePercent,
                pinHint: pinHint,
                level2KioskEnabled: level2KioskEnabled,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionDurationMinutes = const Value.absent(),
                Value<int> maxVolumePercent = const Value.absent(),
                Value<String?> pinHint = const Value.absent(),
                Value<bool> level2KioskEnabled = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ParentSettingsTableCompanion.insert(
                id: id,
                sessionDurationMinutes: sessionDurationMinutes,
                maxVolumePercent: maxVolumePercent,
                pinHint: pinHint,
                level2KioskEnabled: level2KioskEnabled,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ParentSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParentSettingsTableTable,
      ParentSettingsTableData,
      $$ParentSettingsTableTableFilterComposer,
      $$ParentSettingsTableTableOrderingComposer,
      $$ParentSettingsTableTableAnnotationComposer,
      $$ParentSettingsTableTableCreateCompanionBuilder,
      $$ParentSettingsTableTableUpdateCompanionBuilder,
      (
        ParentSettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $ParentSettingsTableTable,
          ParentSettingsTableData
        >,
      ),
      ParentSettingsTableData,
      PrefetchHooks Function()
    >;
typedef $$RecommendationMetricsTableCreateCompanionBuilder =
    RecommendationMetricsCompanion Function({
      required String videoId,
      Value<String> tagsJson,
      Value<String> targetAgeGroup,
      Value<double> completionPercentage,
      Value<int> viewFrequency,
      Value<int> rowid,
    });
typedef $$RecommendationMetricsTableUpdateCompanionBuilder =
    RecommendationMetricsCompanion Function({
      Value<String> videoId,
      Value<String> tagsJson,
      Value<String> targetAgeGroup,
      Value<double> completionPercentage,
      Value<int> viewFrequency,
      Value<int> rowid,
    });

class $$RecommendationMetricsTableFilterComposer
    extends Composer<_$AppDatabase, $RecommendationMetricsTable> {
  $$RecommendationMetricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetAgeGroup => $composableBuilder(
    column: $table.targetAgeGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get completionPercentage => $composableBuilder(
    column: $table.completionPercentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get viewFrequency => $composableBuilder(
    column: $table.viewFrequency,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecommendationMetricsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecommendationMetricsTable> {
  $$RecommendationMetricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetAgeGroup => $composableBuilder(
    column: $table.targetAgeGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get completionPercentage => $composableBuilder(
    column: $table.completionPercentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get viewFrequency => $composableBuilder(
    column: $table.viewFrequency,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecommendationMetricsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecommendationMetricsTable> {
  $$RecommendationMetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get targetAgeGroup => $composableBuilder(
    column: $table.targetAgeGroup,
    builder: (column) => column,
  );

  GeneratedColumn<double> get completionPercentage => $composableBuilder(
    column: $table.completionPercentage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get viewFrequency => $composableBuilder(
    column: $table.viewFrequency,
    builder: (column) => column,
  );
}

class $$RecommendationMetricsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecommendationMetricsTable,
          RecommendationMetric,
          $$RecommendationMetricsTableFilterComposer,
          $$RecommendationMetricsTableOrderingComposer,
          $$RecommendationMetricsTableAnnotationComposer,
          $$RecommendationMetricsTableCreateCompanionBuilder,
          $$RecommendationMetricsTableUpdateCompanionBuilder,
          (
            RecommendationMetric,
            BaseReferences<
              _$AppDatabase,
              $RecommendationMetricsTable,
              RecommendationMetric
            >,
          ),
          RecommendationMetric,
          PrefetchHooks Function()
        > {
  $$RecommendationMetricsTableTableManager(
    _$AppDatabase db,
    $RecommendationMetricsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecommendationMetricsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RecommendationMetricsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RecommendationMetricsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> videoId = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> targetAgeGroup = const Value.absent(),
                Value<double> completionPercentage = const Value.absent(),
                Value<int> viewFrequency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecommendationMetricsCompanion(
                videoId: videoId,
                tagsJson: tagsJson,
                targetAgeGroup: targetAgeGroup,
                completionPercentage: completionPercentage,
                viewFrequency: viewFrequency,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String videoId,
                Value<String> tagsJson = const Value.absent(),
                Value<String> targetAgeGroup = const Value.absent(),
                Value<double> completionPercentage = const Value.absent(),
                Value<int> viewFrequency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecommendationMetricsCompanion.insert(
                videoId: videoId,
                tagsJson: tagsJson,
                targetAgeGroup: targetAgeGroup,
                completionPercentage: completionPercentage,
                viewFrequency: viewFrequency,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecommendationMetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecommendationMetricsTable,
      RecommendationMetric,
      $$RecommendationMetricsTableFilterComposer,
      $$RecommendationMetricsTableOrderingComposer,
      $$RecommendationMetricsTableAnnotationComposer,
      $$RecommendationMetricsTableCreateCompanionBuilder,
      $$RecommendationMetricsTableUpdateCompanionBuilder,
      (
        RecommendationMetric,
        BaseReferences<
          _$AppDatabase,
          $RecommendationMetricsTable,
          RecommendationMetric
        >,
      ),
      RecommendationMetric,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VideosTableTableManager get videos =>
      $$VideosTableTableManager(_db, _db.videos);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$PlaybackHistoryTableTableManager get playbackHistory =>
      $$PlaybackHistoryTableTableManager(_db, _db.playbackHistory);
  $$ParentSettingsTableTableTableManager get parentSettingsTable =>
      $$ParentSettingsTableTableTableManager(_db, _db.parentSettingsTable);
  $$RecommendationMetricsTableTableManager get recommendationMetrics =>
      $$RecommendationMetricsTableTableManager(_db, _db.recommendationMetrics);
}

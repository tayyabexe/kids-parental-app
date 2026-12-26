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
  static const VerificationMeta _sourceKindMeta = const VerificationMeta(
    'sourceKind',
  );
  @override
  late final GeneratedColumn<String> sourceKind = GeneratedColumn<String>(
    'source_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('url'),
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    sourceKind,
    mimeType,
    errorMessage,
    contentHash,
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
    if (data.containsKey('source_kind')) {
      context.handle(
        _sourceKindMeta,
        sourceKind.isAcceptableOrUnknown(data['source_kind']!, _sourceKindMeta),
      );
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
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
      sourceKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_kind'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      ),
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      ),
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

  /// 'url' (downloaded from a link) or 'device' (imported from the phone).
  final String sourceKind;
  final String? mimeType;
  final String? errorMessage;

  /// SHA-256 of the finished file, for duplicate detection (DOWN-05).
  final String? contentHash;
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
    required this.sourceKind,
    this.mimeType,
    this.errorMessage,
    this.contentHash,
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
    map['source_kind'] = Variable<String>(sourceKind);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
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
      sourceKind: Value(sourceKind),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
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
      sourceKind: serializer.fromJson<String>(json['sourceKind']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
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
      'sourceKind': serializer.toJson<String>(sourceKind),
      'mimeType': serializer.toJson<String?>(mimeType),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'contentHash': serializer.toJson<String?>(contentHash),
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
    String? sourceKind,
    Value<String?> mimeType = const Value.absent(),
    Value<String?> errorMessage = const Value.absent(),
    Value<String?> contentHash = const Value.absent(),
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
    sourceKind: sourceKind ?? this.sourceKind,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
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
      sourceKind: data.sourceKind.present
          ? data.sourceKind.value
          : this.sourceKind,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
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
          ..write('createdAt: $createdAt, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('mimeType: $mimeType, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('contentHash: $contentHash')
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
    sourceKind,
    mimeType,
    errorMessage,
    contentHash,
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
          other.createdAt == this.createdAt &&
          other.sourceKind == this.sourceKind &&
          other.mimeType == this.mimeType &&
          other.errorMessage == this.errorMessage &&
          other.contentHash == this.contentHash);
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
  final Value<String> sourceKind;
  final Value<String?> mimeType;
  final Value<String?> errorMessage;
  final Value<String?> contentHash;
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
    this.sourceKind = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.contentHash = const Value.absent(),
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
    this.sourceKind = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.contentHash = const Value.absent(),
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
    Expression<String>? sourceKind,
    Expression<String>? mimeType,
    Expression<String>? errorMessage,
    Expression<String>? contentHash,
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
      if (sourceKind != null) 'source_kind': sourceKind,
      if (mimeType != null) 'mime_type': mimeType,
      if (errorMessage != null) 'error_message': errorMessage,
      if (contentHash != null) 'content_hash': contentHash,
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
    Value<String>? sourceKind,
    Value<String?>? mimeType,
    Value<String?>? errorMessage,
    Value<String?>? contentHash,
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
      sourceKind: sourceKind ?? this.sourceKind,
      mimeType: mimeType ?? this.mimeType,
      errorMessage: errorMessage ?? this.errorMessage,
      contentHash: contentHash ?? this.contentHash,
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
    if (sourceKind.present) {
      map['source_kind'] = Variable<String>(sourceKind.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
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
          ..write('sourceKind: $sourceKind, ')
          ..write('mimeType: $mimeType, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('contentHash: $contentHash, ')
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
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('default'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    videoId,
    positionMs,
    durationMs,
    completed,
    updatedAt,
    profileId,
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
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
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
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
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

  /// Child profile this progress belongs to. Row id is `profileId::videoId`.
  final String profileId;
  const PlaybackHistoryData({
    required this.id,
    required this.videoId,
    required this.positionMs,
    required this.durationMs,
    required this.completed,
    required this.updatedAt,
    required this.profileId,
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
    map['profile_id'] = Variable<String>(profileId);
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
      profileId: Value(profileId),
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
      profileId: serializer.fromJson<String>(json['profileId']),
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
      'profileId': serializer.toJson<String>(profileId),
    };
  }

  PlaybackHistoryData copyWith({
    String? id,
    String? videoId,
    BigInt? positionMs,
    BigInt? durationMs,
    bool? completed,
    DateTime? updatedAt,
    String? profileId,
  }) => PlaybackHistoryData(
    id: id ?? this.id,
    videoId: videoId ?? this.videoId,
    positionMs: positionMs ?? this.positionMs,
    durationMs: durationMs ?? this.durationMs,
    completed: completed ?? this.completed,
    updatedAt: updatedAt ?? this.updatedAt,
    profileId: profileId ?? this.profileId,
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
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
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
          ..write('updatedAt: $updatedAt, ')
          ..write('profileId: $profileId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    videoId,
    positionMs,
    durationMs,
    completed,
    updatedAt,
    profileId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackHistoryData &&
          other.id == this.id &&
          other.videoId == this.videoId &&
          other.positionMs == this.positionMs &&
          other.durationMs == this.durationMs &&
          other.completed == this.completed &&
          other.updatedAt == this.updatedAt &&
          other.profileId == this.profileId);
}

class PlaybackHistoryCompanion extends UpdateCompanion<PlaybackHistoryData> {
  final Value<String> id;
  final Value<String> videoId;
  final Value<BigInt> positionMs;
  final Value<BigInt> durationMs;
  final Value<bool> completed;
  final Value<DateTime> updatedAt;
  final Value<String> profileId;
  final Value<int> rowid;
  const PlaybackHistoryCompanion({
    this.id = const Value.absent(),
    this.videoId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.profileId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaybackHistoryCompanion.insert({
    required String id,
    required String videoId,
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.profileId = const Value.absent(),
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
    Expression<String>? profileId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (videoId != null) 'video_id': videoId,
      if (positionMs != null) 'position_ms': positionMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (completed != null) 'completed': completed,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (profileId != null) 'profile_id': profileId,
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
    Value<String>? profileId,
    Value<int>? rowid,
  }) {
    return PlaybackHistoryCompanion(
      id: id ?? this.id,
      videoId: videoId ?? this.videoId,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
      profileId: profileId ?? this.profileId,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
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
          ..write('profileId: $profileId, ')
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
  static const VerificationMeta _autoplayNextMeta = const VerificationMeta(
    'autoplayNext',
  );
  @override
  late final GeneratedColumn<bool> autoplayNext = GeneratedColumn<bool>(
    'autoplay_next',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("autoplay_next" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sessionPresetsJsonMeta =
      const VerificationMeta('sessionPresetsJson');
  @override
  late final GeneratedColumn<String> sessionPresetsJson =
      GeneratedColumn<String>(
        'session_presets_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[30]'),
      );
  static const VerificationMeta _scheduleJsonMeta = const VerificationMeta(
    'scheduleJson',
  );
  @override
  late final GeneratedColumn<String> scheduleJson = GeneratedColumn<String>(
    'schedule_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _activeProfileIdMeta = const VerificationMeta(
    'activeProfileId',
  );
  @override
  late final GeneratedColumn<String> activeProfileId = GeneratedColumn<String>(
    'active_profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('default'),
  );
  static const VerificationMeta _keepScreenOnMeta = const VerificationMeta(
    'keepScreenOn',
  );
  @override
  late final GeneratedColumn<bool> keepScreenOn = GeneratedColumn<bool>(
    'keep_screen_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("keep_screen_on" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionDurationMinutes,
    maxVolumePercent,
    pinHint,
    level2KioskEnabled,
    updatedAt,
    autoplayNext,
    sessionPresetsJson,
    scheduleJson,
    activeProfileId,
    keepScreenOn,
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
    if (data.containsKey('autoplay_next')) {
      context.handle(
        _autoplayNextMeta,
        autoplayNext.isAcceptableOrUnknown(
          data['autoplay_next']!,
          _autoplayNextMeta,
        ),
      );
    }
    if (data.containsKey('session_presets_json')) {
      context.handle(
        _sessionPresetsJsonMeta,
        sessionPresetsJson.isAcceptableOrUnknown(
          data['session_presets_json']!,
          _sessionPresetsJsonMeta,
        ),
      );
    }
    if (data.containsKey('schedule_json')) {
      context.handle(
        _scheduleJsonMeta,
        scheduleJson.isAcceptableOrUnknown(
          data['schedule_json']!,
          _scheduleJsonMeta,
        ),
      );
    }
    if (data.containsKey('active_profile_id')) {
      context.handle(
        _activeProfileIdMeta,
        activeProfileId.isAcceptableOrUnknown(
          data['active_profile_id']!,
          _activeProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('keep_screen_on')) {
      context.handle(
        _keepScreenOnMeta,
        keepScreenOn.isAcceptableOrUnknown(
          data['keep_screen_on']!,
          _keepScreenOnMeta,
        ),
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
      autoplayNext: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}autoplay_next'],
      )!,
      sessionPresetsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_presets_json'],
      )!,
      scheduleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_json'],
      )!,
      activeProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_profile_id'],
      )!,
      keepScreenOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}keep_screen_on'],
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
  final bool autoplayNext;
  final String sessionPresetsJson;
  final String scheduleJson;
  final String activeProfileId;
  final bool keepScreenOn;
  const ParentSettingsTableData({
    required this.id,
    required this.sessionDurationMinutes,
    required this.maxVolumePercent,
    this.pinHint,
    required this.level2KioskEnabled,
    required this.updatedAt,
    required this.autoplayNext,
    required this.sessionPresetsJson,
    required this.scheduleJson,
    required this.activeProfileId,
    required this.keepScreenOn,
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
    map['autoplay_next'] = Variable<bool>(autoplayNext);
    map['session_presets_json'] = Variable<String>(sessionPresetsJson);
    map['schedule_json'] = Variable<String>(scheduleJson);
    map['active_profile_id'] = Variable<String>(activeProfileId);
    map['keep_screen_on'] = Variable<bool>(keepScreenOn);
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
      autoplayNext: Value(autoplayNext),
      sessionPresetsJson: Value(sessionPresetsJson),
      scheduleJson: Value(scheduleJson),
      activeProfileId: Value(activeProfileId),
      keepScreenOn: Value(keepScreenOn),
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
      autoplayNext: serializer.fromJson<bool>(json['autoplayNext']),
      sessionPresetsJson: serializer.fromJson<String>(
        json['sessionPresetsJson'],
      ),
      scheduleJson: serializer.fromJson<String>(json['scheduleJson']),
      activeProfileId: serializer.fromJson<String>(json['activeProfileId']),
      keepScreenOn: serializer.fromJson<bool>(json['keepScreenOn']),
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
      'autoplayNext': serializer.toJson<bool>(autoplayNext),
      'sessionPresetsJson': serializer.toJson<String>(sessionPresetsJson),
      'scheduleJson': serializer.toJson<String>(scheduleJson),
      'activeProfileId': serializer.toJson<String>(activeProfileId),
      'keepScreenOn': serializer.toJson<bool>(keepScreenOn),
    };
  }

  ParentSettingsTableData copyWith({
    int? id,
    int? sessionDurationMinutes,
    int? maxVolumePercent,
    Value<String?> pinHint = const Value.absent(),
    bool? level2KioskEnabled,
    DateTime? updatedAt,
    bool? autoplayNext,
    String? sessionPresetsJson,
    String? scheduleJson,
    String? activeProfileId,
    bool? keepScreenOn,
  }) => ParentSettingsTableData(
    id: id ?? this.id,
    sessionDurationMinutes:
        sessionDurationMinutes ?? this.sessionDurationMinutes,
    maxVolumePercent: maxVolumePercent ?? this.maxVolumePercent,
    pinHint: pinHint.present ? pinHint.value : this.pinHint,
    level2KioskEnabled: level2KioskEnabled ?? this.level2KioskEnabled,
    updatedAt: updatedAt ?? this.updatedAt,
    autoplayNext: autoplayNext ?? this.autoplayNext,
    sessionPresetsJson: sessionPresetsJson ?? this.sessionPresetsJson,
    scheduleJson: scheduleJson ?? this.scheduleJson,
    activeProfileId: activeProfileId ?? this.activeProfileId,
    keepScreenOn: keepScreenOn ?? this.keepScreenOn,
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
      autoplayNext: data.autoplayNext.present
          ? data.autoplayNext.value
          : this.autoplayNext,
      sessionPresetsJson: data.sessionPresetsJson.present
          ? data.sessionPresetsJson.value
          : this.sessionPresetsJson,
      scheduleJson: data.scheduleJson.present
          ? data.scheduleJson.value
          : this.scheduleJson,
      activeProfileId: data.activeProfileId.present
          ? data.activeProfileId.value
          : this.activeProfileId,
      keepScreenOn: data.keepScreenOn.present
          ? data.keepScreenOn.value
          : this.keepScreenOn,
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
          ..write('updatedAt: $updatedAt, ')
          ..write('autoplayNext: $autoplayNext, ')
          ..write('sessionPresetsJson: $sessionPresetsJson, ')
          ..write('scheduleJson: $scheduleJson, ')
          ..write('activeProfileId: $activeProfileId, ')
          ..write('keepScreenOn: $keepScreenOn')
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
    autoplayNext,
    sessionPresetsJson,
    scheduleJson,
    activeProfileId,
    keepScreenOn,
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
          other.updatedAt == this.updatedAt &&
          other.autoplayNext == this.autoplayNext &&
          other.sessionPresetsJson == this.sessionPresetsJson &&
          other.scheduleJson == this.scheduleJson &&
          other.activeProfileId == this.activeProfileId &&
          other.keepScreenOn == this.keepScreenOn);
}

class ParentSettingsTableCompanion
    extends UpdateCompanion<ParentSettingsTableData> {
  final Value<int> id;
  final Value<int> sessionDurationMinutes;
  final Value<int> maxVolumePercent;
  final Value<String?> pinHint;
  final Value<bool> level2KioskEnabled;
  final Value<DateTime> updatedAt;
  final Value<bool> autoplayNext;
  final Value<String> sessionPresetsJson;
  final Value<String> scheduleJson;
  final Value<String> activeProfileId;
  final Value<bool> keepScreenOn;
  const ParentSettingsTableCompanion({
    this.id = const Value.absent(),
    this.sessionDurationMinutes = const Value.absent(),
    this.maxVolumePercent = const Value.absent(),
    this.pinHint = const Value.absent(),
    this.level2KioskEnabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.autoplayNext = const Value.absent(),
    this.sessionPresetsJson = const Value.absent(),
    this.scheduleJson = const Value.absent(),
    this.activeProfileId = const Value.absent(),
    this.keepScreenOn = const Value.absent(),
  });
  ParentSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.sessionDurationMinutes = const Value.absent(),
    this.maxVolumePercent = const Value.absent(),
    this.pinHint = const Value.absent(),
    this.level2KioskEnabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.autoplayNext = const Value.absent(),
    this.sessionPresetsJson = const Value.absent(),
    this.scheduleJson = const Value.absent(),
    this.activeProfileId = const Value.absent(),
    this.keepScreenOn = const Value.absent(),
  });
  static Insertable<ParentSettingsTableData> custom({
    Expression<int>? id,
    Expression<int>? sessionDurationMinutes,
    Expression<int>? maxVolumePercent,
    Expression<String>? pinHint,
    Expression<bool>? level2KioskEnabled,
    Expression<DateTime>? updatedAt,
    Expression<bool>? autoplayNext,
    Expression<String>? sessionPresetsJson,
    Expression<String>? scheduleJson,
    Expression<String>? activeProfileId,
    Expression<bool>? keepScreenOn,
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
      if (autoplayNext != null) 'autoplay_next': autoplayNext,
      if (sessionPresetsJson != null)
        'session_presets_json': sessionPresetsJson,
      if (scheduleJson != null) 'schedule_json': scheduleJson,
      if (activeProfileId != null) 'active_profile_id': activeProfileId,
      if (keepScreenOn != null) 'keep_screen_on': keepScreenOn,
    });
  }

  ParentSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionDurationMinutes,
    Value<int>? maxVolumePercent,
    Value<String?>? pinHint,
    Value<bool>? level2KioskEnabled,
    Value<DateTime>? updatedAt,
    Value<bool>? autoplayNext,
    Value<String>? sessionPresetsJson,
    Value<String>? scheduleJson,
    Value<String>? activeProfileId,
    Value<bool>? keepScreenOn,
  }) {
    return ParentSettingsTableCompanion(
      id: id ?? this.id,
      sessionDurationMinutes:
          sessionDurationMinutes ?? this.sessionDurationMinutes,
      maxVolumePercent: maxVolumePercent ?? this.maxVolumePercent,
      pinHint: pinHint ?? this.pinHint,
      level2KioskEnabled: level2KioskEnabled ?? this.level2KioskEnabled,
      updatedAt: updatedAt ?? this.updatedAt,
      autoplayNext: autoplayNext ?? this.autoplayNext,
      sessionPresetsJson: sessionPresetsJson ?? this.sessionPresetsJson,
      scheduleJson: scheduleJson ?? this.scheduleJson,
      activeProfileId: activeProfileId ?? this.activeProfileId,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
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
    if (autoplayNext.present) {
      map['autoplay_next'] = Variable<bool>(autoplayNext.value);
    }
    if (sessionPresetsJson.present) {
      map['session_presets_json'] = Variable<String>(sessionPresetsJson.value);
    }
    if (scheduleJson.present) {
      map['schedule_json'] = Variable<String>(scheduleJson.value);
    }
    if (activeProfileId.present) {
      map['active_profile_id'] = Variable<String>(activeProfileId.value);
    }
    if (keepScreenOn.present) {
      map['keep_screen_on'] = Variable<bool>(keepScreenOn.value);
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
          ..write('updatedAt: $updatedAt, ')
          ..write('autoplayNext: $autoplayNext, ')
          ..write('sessionPresetsJson: $sessionPresetsJson, ')
          ..write('scheduleJson: $scheduleJson, ')
          ..write('activeProfileId: $activeProfileId, ')
          ..write('keepScreenOn: $keepScreenOn')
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

class $DownloadTasksTable extends DownloadTasks
    with TableInfo<$DownloadTasksTable, DownloadTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadTasksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesReceivedMeta = const VerificationMeta(
    'bytesReceived',
  );
  @override
  late final GeneratedColumn<int> bytesReceived = GeneratedColumn<int>(
    'bytes_received',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalBytesMeta = const VerificationMeta(
    'totalBytes',
  );
  @override
  late final GeneratedColumn<int> totalBytes = GeneratedColumn<int>(
    'total_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    url,
    status,
    bytesReceived,
    totalBytes,
    progress,
    attempts,
    errorMessage,
    filePath,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadTask> instance, {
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
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('bytes_received')) {
      context.handle(
        _bytesReceivedMeta,
        bytesReceived.isAcceptableOrUnknown(
          data['bytes_received']!,
          _bytesReceivedMeta,
        ),
      );
    }
    if (data.containsKey('total_bytes')) {
      context.handle(
        _totalBytesMeta,
        totalBytes.isAcceptableOrUnknown(data['total_bytes']!, _totalBytesMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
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
  DownloadTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadTask(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      bytesReceived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes_received'],
      )!,
      totalBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_bytes'],
      ),
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DownloadTasksTable createAlias(String alias) {
    return $DownloadTasksTable(attachedDatabase, alias);
  }
}

class DownloadTask extends DataClass implements Insertable<DownloadTask> {
  /// background_downloader task id.
  final String id;
  final String videoId;
  final String url;

  /// queued | downloading | paused | completed | failed | cancelled
  final String status;
  final int bytesReceived;
  final int? totalBytes;
  final double progress;
  final int attempts;
  final String? errorMessage;

  /// Absolute target path of the file.
  final String? filePath;
  final DateTime createdAt;
  final DateTime updatedAt;
  const DownloadTask({
    required this.id,
    required this.videoId,
    required this.url,
    required this.status,
    required this.bytesReceived,
    this.totalBytes,
    required this.progress,
    required this.attempts,
    this.errorMessage,
    this.filePath,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['video_id'] = Variable<String>(videoId);
    map['url'] = Variable<String>(url);
    map['status'] = Variable<String>(status);
    map['bytes_received'] = Variable<int>(bytesReceived);
    if (!nullToAbsent || totalBytes != null) {
      map['total_bytes'] = Variable<int>(totalBytes);
    }
    map['progress'] = Variable<double>(progress);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DownloadTasksCompanion toCompanion(bool nullToAbsent) {
    return DownloadTasksCompanion(
      id: Value(id),
      videoId: Value(videoId),
      url: Value(url),
      status: Value(status),
      bytesReceived: Value(bytesReceived),
      totalBytes: totalBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(totalBytes),
      progress: Value(progress),
      attempts: Value(attempts),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DownloadTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadTask(
      id: serializer.fromJson<String>(json['id']),
      videoId: serializer.fromJson<String>(json['videoId']),
      url: serializer.fromJson<String>(json['url']),
      status: serializer.fromJson<String>(json['status']),
      bytesReceived: serializer.fromJson<int>(json['bytesReceived']),
      totalBytes: serializer.fromJson<int?>(json['totalBytes']),
      progress: serializer.fromJson<double>(json['progress']),
      attempts: serializer.fromJson<int>(json['attempts']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'videoId': serializer.toJson<String>(videoId),
      'url': serializer.toJson<String>(url),
      'status': serializer.toJson<String>(status),
      'bytesReceived': serializer.toJson<int>(bytesReceived),
      'totalBytes': serializer.toJson<int?>(totalBytes),
      'progress': serializer.toJson<double>(progress),
      'attempts': serializer.toJson<int>(attempts),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'filePath': serializer.toJson<String?>(filePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DownloadTask copyWith({
    String? id,
    String? videoId,
    String? url,
    String? status,
    int? bytesReceived,
    Value<int?> totalBytes = const Value.absent(),
    double? progress,
    int? attempts,
    Value<String?> errorMessage = const Value.absent(),
    Value<String?> filePath = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => DownloadTask(
    id: id ?? this.id,
    videoId: videoId ?? this.videoId,
    url: url ?? this.url,
    status: status ?? this.status,
    bytesReceived: bytesReceived ?? this.bytesReceived,
    totalBytes: totalBytes.present ? totalBytes.value : this.totalBytes,
    progress: progress ?? this.progress,
    attempts: attempts ?? this.attempts,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    filePath: filePath.present ? filePath.value : this.filePath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DownloadTask copyWithCompanion(DownloadTasksCompanion data) {
    return DownloadTask(
      id: data.id.present ? data.id.value : this.id,
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      url: data.url.present ? data.url.value : this.url,
      status: data.status.present ? data.status.value : this.status,
      bytesReceived: data.bytesReceived.present
          ? data.bytesReceived.value
          : this.bytesReceived,
      totalBytes: data.totalBytes.present
          ? data.totalBytes.value
          : this.totalBytes,
      progress: data.progress.present ? data.progress.value : this.progress,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadTask(')
          ..write('id: $id, ')
          ..write('videoId: $videoId, ')
          ..write('url: $url, ')
          ..write('status: $status, ')
          ..write('bytesReceived: $bytesReceived, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('progress: $progress, ')
          ..write('attempts: $attempts, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('filePath: $filePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    videoId,
    url,
    status,
    bytesReceived,
    totalBytes,
    progress,
    attempts,
    errorMessage,
    filePath,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadTask &&
          other.id == this.id &&
          other.videoId == this.videoId &&
          other.url == this.url &&
          other.status == this.status &&
          other.bytesReceived == this.bytesReceived &&
          other.totalBytes == this.totalBytes &&
          other.progress == this.progress &&
          other.attempts == this.attempts &&
          other.errorMessage == this.errorMessage &&
          other.filePath == this.filePath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DownloadTasksCompanion extends UpdateCompanion<DownloadTask> {
  final Value<String> id;
  final Value<String> videoId;
  final Value<String> url;
  final Value<String> status;
  final Value<int> bytesReceived;
  final Value<int?> totalBytes;
  final Value<double> progress;
  final Value<int> attempts;
  final Value<String?> errorMessage;
  final Value<String?> filePath;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DownloadTasksCompanion({
    this.id = const Value.absent(),
    this.videoId = const Value.absent(),
    this.url = const Value.absent(),
    this.status = const Value.absent(),
    this.bytesReceived = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.progress = const Value.absent(),
    this.attempts = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.filePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadTasksCompanion.insert({
    required String id,
    required String videoId,
    required String url,
    required String status,
    this.bytesReceived = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.progress = const Value.absent(),
    this.attempts = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.filePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       videoId = Value(videoId),
       url = Value(url),
       status = Value(status);
  static Insertable<DownloadTask> custom({
    Expression<String>? id,
    Expression<String>? videoId,
    Expression<String>? url,
    Expression<String>? status,
    Expression<int>? bytesReceived,
    Expression<int>? totalBytes,
    Expression<double>? progress,
    Expression<int>? attempts,
    Expression<String>? errorMessage,
    Expression<String>? filePath,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (videoId != null) 'video_id': videoId,
      if (url != null) 'url': url,
      if (status != null) 'status': status,
      if (bytesReceived != null) 'bytes_received': bytesReceived,
      if (totalBytes != null) 'total_bytes': totalBytes,
      if (progress != null) 'progress': progress,
      if (attempts != null) 'attempts': attempts,
      if (errorMessage != null) 'error_message': errorMessage,
      if (filePath != null) 'file_path': filePath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? videoId,
    Value<String>? url,
    Value<String>? status,
    Value<int>? bytesReceived,
    Value<int?>? totalBytes,
    Value<double>? progress,
    Value<int>? attempts,
    Value<String?>? errorMessage,
    Value<String?>? filePath,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DownloadTasksCompanion(
      id: id ?? this.id,
      videoId: videoId ?? this.videoId,
      url: url ?? this.url,
      status: status ?? this.status,
      bytesReceived: bytesReceived ?? this.bytesReceived,
      totalBytes: totalBytes ?? this.totalBytes,
      progress: progress ?? this.progress,
      attempts: attempts ?? this.attempts,
      errorMessage: errorMessage ?? this.errorMessage,
      filePath: filePath ?? this.filePath,
      createdAt: createdAt ?? this.createdAt,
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
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (bytesReceived.present) {
      map['bytes_received'] = Variable<int>(bytesReceived.value);
    }
    if (totalBytes.present) {
      map['total_bytes'] = Variable<int>(totalBytes.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('DownloadTasksCompanion(')
          ..write('id: $id, ')
          ..write('videoId: $videoId, ')
          ..write('url: $url, ')
          ..write('status: $status, ')
          ..write('bytesReceived: $bytesReceived, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('progress: $progress, ')
          ..write('attempts: $attempts, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('filePath: $filePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChildProfilesTable extends ChildProfiles
    with TableInfo<$ChildProfilesTable, ChildProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChildProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _avatarKeyMeta = const VerificationMeta(
    'avatarKey',
  );
  @override
  late final GeneratedColumn<String> avatarKey = GeneratedColumn<String>(
    'avatar_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fox'),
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
    name,
    avatarKey,
    isDefault,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'child_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChildProfileRow> instance, {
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
    if (data.containsKey('avatar_key')) {
      context.handle(
        _avatarKeyMeta,
        avatarKey.isAcceptableOrUnknown(data['avatar_key']!, _avatarKeyMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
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
  ChildProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChildProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      avatarKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_key'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChildProfilesTable createAlias(String alias) {
    return $ChildProfilesTable(attachedDatabase, alias);
  }
}

class ChildProfileRow extends DataClass implements Insertable<ChildProfileRow> {
  final String id;
  final String name;
  final String avatarKey;
  final bool isDefault;
  final DateTime createdAt;
  const ChildProfileRow({
    required this.id,
    required this.name,
    required this.avatarKey,
    required this.isDefault,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['avatar_key'] = Variable<String>(avatarKey);
    map['is_default'] = Variable<bool>(isDefault);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChildProfilesCompanion toCompanion(bool nullToAbsent) {
    return ChildProfilesCompanion(
      id: Value(id),
      name: Value(name),
      avatarKey: Value(avatarKey),
      isDefault: Value(isDefault),
      createdAt: Value(createdAt),
    );
  }

  factory ChildProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChildProfileRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatarKey: serializer.fromJson<String>(json['avatarKey']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'avatarKey': serializer.toJson<String>(avatarKey),
      'isDefault': serializer.toJson<bool>(isDefault),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChildProfileRow copyWith({
    String? id,
    String? name,
    String? avatarKey,
    bool? isDefault,
    DateTime? createdAt,
  }) => ChildProfileRow(
    id: id ?? this.id,
    name: name ?? this.name,
    avatarKey: avatarKey ?? this.avatarKey,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt ?? this.createdAt,
  );
  ChildProfileRow copyWithCompanion(ChildProfilesCompanion data) {
    return ChildProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatarKey: data.avatarKey.present ? data.avatarKey.value : this.avatarKey,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChildProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatarKey: $avatarKey, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, avatarKey, isDefault, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChildProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatarKey == this.avatarKey &&
          other.isDefault == this.isDefault &&
          other.createdAt == this.createdAt);
}

class ChildProfilesCompanion extends UpdateCompanion<ChildProfileRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> avatarKey;
  final Value<bool> isDefault;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ChildProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatarKey = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChildProfilesCompanion.insert({
    required String id,
    required String name,
    this.avatarKey = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<ChildProfileRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? avatarKey,
    Expression<bool>? isDefault,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatarKey != null) 'avatar_key': avatarKey,
      if (isDefault != null) 'is_default': isDefault,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChildProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? avatarKey,
    Value<bool>? isDefault,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ChildProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarKey: avatarKey ?? this.avatarKey,
      isDefault: isDefault ?? this.isDefault,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (avatarKey.present) {
      map['avatar_key'] = Variable<String>(avatarKey.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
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
    return (StringBuffer('ChildProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatarKey: $avatarKey, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WatchEventsTable extends WatchEvents
    with TableInfo<$WatchEventsTable, WatchEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _videoTitleMeta = const VerificationMeta(
    'videoTitle',
  );
  @override
  late final GeneratedColumn<String> videoTitle = GeneratedColumn<String>(
    'video_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _watchedAtMeta = const VerificationMeta(
    'watchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> watchedAt = GeneratedColumn<DateTime>(
    'watched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _watchedMsMeta = const VerificationMeta(
    'watchedMs',
  );
  @override
  late final GeneratedColumn<int> watchedMs = GeneratedColumn<int>(
    'watched_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    videoId,
    profileId,
    categoryId,
    videoTitle,
    watchedAt,
    watchedMs,
    completed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('video_title')) {
      context.handle(
        _videoTitleMeta,
        videoTitle.isAcceptableOrUnknown(data['video_title']!, _videoTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_videoTitleMeta);
    }
    if (data.containsKey('watched_at')) {
      context.handle(
        _watchedAtMeta,
        watchedAt.isAcceptableOrUnknown(data['watched_at']!, _watchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_watchedAtMeta);
    }
    if (data.containsKey('watched_ms')) {
      context.handle(
        _watchedMsMeta,
        watchedMs.isAcceptableOrUnknown(data['watched_ms']!, _watchedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_watchedMsMeta);
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WatchEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      videoTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_title'],
      )!,
      watchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}watched_at'],
      )!,
      watchedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}watched_ms'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
    );
  }

  @override
  $WatchEventsTable createAlias(String alias) {
    return $WatchEventsTable(attachedDatabase, alias);
  }
}

class WatchEvent extends DataClass implements Insertable<WatchEvent> {
  final int id;
  final String videoId;
  final String profileId;
  final String categoryId;
  final String videoTitle;
  final DateTime watchedAt;
  final int watchedMs;
  final bool completed;
  const WatchEvent({
    required this.id,
    required this.videoId,
    required this.profileId,
    required this.categoryId,
    required this.videoTitle,
    required this.watchedAt,
    required this.watchedMs,
    required this.completed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['video_id'] = Variable<String>(videoId);
    map['profile_id'] = Variable<String>(profileId);
    map['category_id'] = Variable<String>(categoryId);
    map['video_title'] = Variable<String>(videoTitle);
    map['watched_at'] = Variable<DateTime>(watchedAt);
    map['watched_ms'] = Variable<int>(watchedMs);
    map['completed'] = Variable<bool>(completed);
    return map;
  }

  WatchEventsCompanion toCompanion(bool nullToAbsent) {
    return WatchEventsCompanion(
      id: Value(id),
      videoId: Value(videoId),
      profileId: Value(profileId),
      categoryId: Value(categoryId),
      videoTitle: Value(videoTitle),
      watchedAt: Value(watchedAt),
      watchedMs: Value(watchedMs),
      completed: Value(completed),
    );
  }

  factory WatchEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchEvent(
      id: serializer.fromJson<int>(json['id']),
      videoId: serializer.fromJson<String>(json['videoId']),
      profileId: serializer.fromJson<String>(json['profileId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      videoTitle: serializer.fromJson<String>(json['videoTitle']),
      watchedAt: serializer.fromJson<DateTime>(json['watchedAt']),
      watchedMs: serializer.fromJson<int>(json['watchedMs']),
      completed: serializer.fromJson<bool>(json['completed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'videoId': serializer.toJson<String>(videoId),
      'profileId': serializer.toJson<String>(profileId),
      'categoryId': serializer.toJson<String>(categoryId),
      'videoTitle': serializer.toJson<String>(videoTitle),
      'watchedAt': serializer.toJson<DateTime>(watchedAt),
      'watchedMs': serializer.toJson<int>(watchedMs),
      'completed': serializer.toJson<bool>(completed),
    };
  }

  WatchEvent copyWith({
    int? id,
    String? videoId,
    String? profileId,
    String? categoryId,
    String? videoTitle,
    DateTime? watchedAt,
    int? watchedMs,
    bool? completed,
  }) => WatchEvent(
    id: id ?? this.id,
    videoId: videoId ?? this.videoId,
    profileId: profileId ?? this.profileId,
    categoryId: categoryId ?? this.categoryId,
    videoTitle: videoTitle ?? this.videoTitle,
    watchedAt: watchedAt ?? this.watchedAt,
    watchedMs: watchedMs ?? this.watchedMs,
    completed: completed ?? this.completed,
  );
  WatchEvent copyWithCompanion(WatchEventsCompanion data) {
    return WatchEvent(
      id: data.id.present ? data.id.value : this.id,
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      videoTitle: data.videoTitle.present
          ? data.videoTitle.value
          : this.videoTitle,
      watchedAt: data.watchedAt.present ? data.watchedAt.value : this.watchedAt,
      watchedMs: data.watchedMs.present ? data.watchedMs.value : this.watchedMs,
      completed: data.completed.present ? data.completed.value : this.completed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchEvent(')
          ..write('id: $id, ')
          ..write('videoId: $videoId, ')
          ..write('profileId: $profileId, ')
          ..write('categoryId: $categoryId, ')
          ..write('videoTitle: $videoTitle, ')
          ..write('watchedAt: $watchedAt, ')
          ..write('watchedMs: $watchedMs, ')
          ..write('completed: $completed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    videoId,
    profileId,
    categoryId,
    videoTitle,
    watchedAt,
    watchedMs,
    completed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchEvent &&
          other.id == this.id &&
          other.videoId == this.videoId &&
          other.profileId == this.profileId &&
          other.categoryId == this.categoryId &&
          other.videoTitle == this.videoTitle &&
          other.watchedAt == this.watchedAt &&
          other.watchedMs == this.watchedMs &&
          other.completed == this.completed);
}

class WatchEventsCompanion extends UpdateCompanion<WatchEvent> {
  final Value<int> id;
  final Value<String> videoId;
  final Value<String> profileId;
  final Value<String> categoryId;
  final Value<String> videoTitle;
  final Value<DateTime> watchedAt;
  final Value<int> watchedMs;
  final Value<bool> completed;
  const WatchEventsCompanion({
    this.id = const Value.absent(),
    this.videoId = const Value.absent(),
    this.profileId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.videoTitle = const Value.absent(),
    this.watchedAt = const Value.absent(),
    this.watchedMs = const Value.absent(),
    this.completed = const Value.absent(),
  });
  WatchEventsCompanion.insert({
    this.id = const Value.absent(),
    required String videoId,
    required String profileId,
    required String categoryId,
    required String videoTitle,
    required DateTime watchedAt,
    required int watchedMs,
    this.completed = const Value.absent(),
  }) : videoId = Value(videoId),
       profileId = Value(profileId),
       categoryId = Value(categoryId),
       videoTitle = Value(videoTitle),
       watchedAt = Value(watchedAt),
       watchedMs = Value(watchedMs);
  static Insertable<WatchEvent> custom({
    Expression<int>? id,
    Expression<String>? videoId,
    Expression<String>? profileId,
    Expression<String>? categoryId,
    Expression<String>? videoTitle,
    Expression<DateTime>? watchedAt,
    Expression<int>? watchedMs,
    Expression<bool>? completed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (videoId != null) 'video_id': videoId,
      if (profileId != null) 'profile_id': profileId,
      if (categoryId != null) 'category_id': categoryId,
      if (videoTitle != null) 'video_title': videoTitle,
      if (watchedAt != null) 'watched_at': watchedAt,
      if (watchedMs != null) 'watched_ms': watchedMs,
      if (completed != null) 'completed': completed,
    });
  }

  WatchEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? videoId,
    Value<String>? profileId,
    Value<String>? categoryId,
    Value<String>? videoTitle,
    Value<DateTime>? watchedAt,
    Value<int>? watchedMs,
    Value<bool>? completed,
  }) {
    return WatchEventsCompanion(
      id: id ?? this.id,
      videoId: videoId ?? this.videoId,
      profileId: profileId ?? this.profileId,
      categoryId: categoryId ?? this.categoryId,
      videoTitle: videoTitle ?? this.videoTitle,
      watchedAt: watchedAt ?? this.watchedAt,
      watchedMs: watchedMs ?? this.watchedMs,
      completed: completed ?? this.completed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (videoTitle.present) {
      map['video_title'] = Variable<String>(videoTitle.value);
    }
    if (watchedAt.present) {
      map['watched_at'] = Variable<DateTime>(watchedAt.value);
    }
    if (watchedMs.present) {
      map['watched_ms'] = Variable<int>(watchedMs.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchEventsCompanion(')
          ..write('id: $id, ')
          ..write('videoId: $videoId, ')
          ..write('profileId: $profileId, ')
          ..write('categoryId: $categoryId, ')
          ..write('videoTitle: $videoTitle, ')
          ..write('watchedAt: $watchedAt, ')
          ..write('watchedMs: $watchedMs, ')
          ..write('completed: $completed')
          ..write(')'))
        .toString();
  }
}

class $KidsSessionsTable extends KidsSessions
    with TableInfo<$KidsSessionsTable, KidsSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KidsSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedMinutesMeta = const VerificationMeta(
    'plannedMinutes',
  );
  @override
  late final GeneratedColumn<int> plannedMinutes = GeneratedColumn<int>(
    'planned_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    startedAt,
    plannedMinutes,
    endedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kids_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<KidsSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('planned_minutes')) {
      context.handle(
        _plannedMinutesMeta,
        plannedMinutes.isAcceptableOrUnknown(
          data['planned_minutes']!,
          _plannedMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedMinutesMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KidsSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KidsSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      plannedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_minutes'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
    );
  }

  @override
  $KidsSessionsTable createAlias(String alias) {
    return $KidsSessionsTable(attachedDatabase, alias);
  }
}

class KidsSession extends DataClass implements Insertable<KidsSession> {
  final int id;
  final String profileId;
  final DateTime startedAt;
  final int plannedMinutes;
  final DateTime? endedAt;
  const KidsSession({
    required this.id,
    required this.profileId,
    required this.startedAt,
    required this.plannedMinutes,
    this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['planned_minutes'] = Variable<int>(plannedMinutes);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    return map;
  }

  KidsSessionsCompanion toCompanion(bool nullToAbsent) {
    return KidsSessionsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      startedAt: Value(startedAt),
      plannedMinutes: Value(plannedMinutes),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
    );
  }

  factory KidsSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KidsSession(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      plannedMinutes: serializer.fromJson<int>(json['plannedMinutes']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<String>(profileId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'plannedMinutes': serializer.toJson<int>(plannedMinutes),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
    };
  }

  KidsSession copyWith({
    int? id,
    String? profileId,
    DateTime? startedAt,
    int? plannedMinutes,
    Value<DateTime?> endedAt = const Value.absent(),
  }) => KidsSession(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    startedAt: startedAt ?? this.startedAt,
    plannedMinutes: plannedMinutes ?? this.plannedMinutes,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
  );
  KidsSession copyWithCompanion(KidsSessionsCompanion data) {
    return KidsSession(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      plannedMinutes: data.plannedMinutes.present
          ? data.plannedMinutes.value
          : this.plannedMinutes,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KidsSession(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('startedAt: $startedAt, ')
          ..write('plannedMinutes: $plannedMinutes, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, profileId, startedAt, plannedMinutes, endedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KidsSession &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.startedAt == this.startedAt &&
          other.plannedMinutes == this.plannedMinutes &&
          other.endedAt == this.endedAt);
}

class KidsSessionsCompanion extends UpdateCompanion<KidsSession> {
  final Value<int> id;
  final Value<String> profileId;
  final Value<DateTime> startedAt;
  final Value<int> plannedMinutes;
  final Value<DateTime?> endedAt;
  const KidsSessionsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.plannedMinutes = const Value.absent(),
    this.endedAt = const Value.absent(),
  });
  KidsSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String profileId,
    required DateTime startedAt,
    required int plannedMinutes,
    this.endedAt = const Value.absent(),
  }) : profileId = Value(profileId),
       startedAt = Value(startedAt),
       plannedMinutes = Value(plannedMinutes);
  static Insertable<KidsSession> custom({
    Expression<int>? id,
    Expression<String>? profileId,
    Expression<DateTime>? startedAt,
    Expression<int>? plannedMinutes,
    Expression<DateTime>? endedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (startedAt != null) 'started_at': startedAt,
      if (plannedMinutes != null) 'planned_minutes': plannedMinutes,
      if (endedAt != null) 'ended_at': endedAt,
    });
  }

  KidsSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? profileId,
    Value<DateTime>? startedAt,
    Value<int>? plannedMinutes,
    Value<DateTime?>? endedAt,
  }) {
    return KidsSessionsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      startedAt: startedAt ?? this.startedAt,
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
      endedAt: endedAt ?? this.endedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (plannedMinutes.present) {
      map['planned_minutes'] = Variable<int>(plannedMinutes.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KidsSessionsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('startedAt: $startedAt, ')
          ..write('plannedMinutes: $plannedMinutes, ')
          ..write('endedAt: $endedAt')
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
  late final $DownloadTasksTable downloadTasks = $DownloadTasksTable(this);
  late final $ChildProfilesTable childProfiles = $ChildProfilesTable(this);
  late final $WatchEventsTable watchEvents = $WatchEventsTable(this);
  late final $KidsSessionsTable kidsSessions = $KidsSessionsTable(this);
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
    downloadTasks,
    childProfiles,
    watchEvents,
    kidsSessions,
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
      Value<String> sourceKind,
      Value<String?> mimeType,
      Value<String?> errorMessage,
      Value<String?> contentHash,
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
      Value<String> sourceKind,
      Value<String?> mimeType,
      Value<String?> errorMessage,
      Value<String?> contentHash,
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

  ColumnFilters<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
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

  ColumnOrderings<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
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

  GeneratedColumn<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );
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
                Value<String> sourceKind = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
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
                sourceKind: sourceKind,
                mimeType: mimeType,
                errorMessage: errorMessage,
                contentHash: contentHash,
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
                Value<String> sourceKind = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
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
                sourceKind: sourceKind,
                mimeType: mimeType,
                errorMessage: errorMessage,
                contentHash: contentHash,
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
      Value<String> profileId,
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
      Value<String> profileId,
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

  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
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

  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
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

  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);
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
                Value<String> profileId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackHistoryCompanion(
                id: id,
                videoId: videoId,
                positionMs: positionMs,
                durationMs: durationMs,
                completed: completed,
                updatedAt: updatedAt,
                profileId: profileId,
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
                Value<String> profileId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackHistoryCompanion.insert(
                id: id,
                videoId: videoId,
                positionMs: positionMs,
                durationMs: durationMs,
                completed: completed,
                updatedAt: updatedAt,
                profileId: profileId,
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
      Value<bool> autoplayNext,
      Value<String> sessionPresetsJson,
      Value<String> scheduleJson,
      Value<String> activeProfileId,
      Value<bool> keepScreenOn,
    });
typedef $$ParentSettingsTableTableUpdateCompanionBuilder =
    ParentSettingsTableCompanion Function({
      Value<int> id,
      Value<int> sessionDurationMinutes,
      Value<int> maxVolumePercent,
      Value<String?> pinHint,
      Value<bool> level2KioskEnabled,
      Value<DateTime> updatedAt,
      Value<bool> autoplayNext,
      Value<String> sessionPresetsJson,
      Value<String> scheduleJson,
      Value<String> activeProfileId,
      Value<bool> keepScreenOn,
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

  ColumnFilters<bool> get autoplayNext => $composableBuilder(
    column: $table.autoplayNext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionPresetsJson => $composableBuilder(
    column: $table.sessionPresetsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleJson => $composableBuilder(
    column: $table.scheduleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeProfileId => $composableBuilder(
    column: $table.activeProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keepScreenOn => $composableBuilder(
    column: $table.keepScreenOn,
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

  ColumnOrderings<bool> get autoplayNext => $composableBuilder(
    column: $table.autoplayNext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionPresetsJson => $composableBuilder(
    column: $table.sessionPresetsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleJson => $composableBuilder(
    column: $table.scheduleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeProfileId => $composableBuilder(
    column: $table.activeProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keepScreenOn => $composableBuilder(
    column: $table.keepScreenOn,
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

  GeneratedColumn<bool> get autoplayNext => $composableBuilder(
    column: $table.autoplayNext,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionPresetsJson => $composableBuilder(
    column: $table.sessionPresetsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scheduleJson => $composableBuilder(
    column: $table.scheduleJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeProfileId => $composableBuilder(
    column: $table.activeProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get keepScreenOn => $composableBuilder(
    column: $table.keepScreenOn,
    builder: (column) => column,
  );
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
                Value<bool> autoplayNext = const Value.absent(),
                Value<String> sessionPresetsJson = const Value.absent(),
                Value<String> scheduleJson = const Value.absent(),
                Value<String> activeProfileId = const Value.absent(),
                Value<bool> keepScreenOn = const Value.absent(),
              }) => ParentSettingsTableCompanion(
                id: id,
                sessionDurationMinutes: sessionDurationMinutes,
                maxVolumePercent: maxVolumePercent,
                pinHint: pinHint,
                level2KioskEnabled: level2KioskEnabled,
                updatedAt: updatedAt,
                autoplayNext: autoplayNext,
                sessionPresetsJson: sessionPresetsJson,
                scheduleJson: scheduleJson,
                activeProfileId: activeProfileId,
                keepScreenOn: keepScreenOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionDurationMinutes = const Value.absent(),
                Value<int> maxVolumePercent = const Value.absent(),
                Value<String?> pinHint = const Value.absent(),
                Value<bool> level2KioskEnabled = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> autoplayNext = const Value.absent(),
                Value<String> sessionPresetsJson = const Value.absent(),
                Value<String> scheduleJson = const Value.absent(),
                Value<String> activeProfileId = const Value.absent(),
                Value<bool> keepScreenOn = const Value.absent(),
              }) => ParentSettingsTableCompanion.insert(
                id: id,
                sessionDurationMinutes: sessionDurationMinutes,
                maxVolumePercent: maxVolumePercent,
                pinHint: pinHint,
                level2KioskEnabled: level2KioskEnabled,
                updatedAt: updatedAt,
                autoplayNext: autoplayNext,
                sessionPresetsJson: sessionPresetsJson,
                scheduleJson: scheduleJson,
                activeProfileId: activeProfileId,
                keepScreenOn: keepScreenOn,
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
typedef $$DownloadTasksTableCreateCompanionBuilder =
    DownloadTasksCompanion Function({
      required String id,
      required String videoId,
      required String url,
      required String status,
      Value<int> bytesReceived,
      Value<int?> totalBytes,
      Value<double> progress,
      Value<int> attempts,
      Value<String?> errorMessage,
      Value<String?> filePath,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$DownloadTasksTableUpdateCompanionBuilder =
    DownloadTasksCompanion Function({
      Value<String> id,
      Value<String> videoId,
      Value<String> url,
      Value<String> status,
      Value<int> bytesReceived,
      Value<int?> totalBytes,
      Value<double> progress,
      Value<int> attempts,
      Value<String?> errorMessage,
      Value<String?> filePath,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DownloadTasksTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableFilterComposer({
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

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytesReceived => $composableBuilder(
    column: $table.bytesReceived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableOrderingComposer({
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

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytesReceived => $composableBuilder(
    column: $table.bytesReceived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableAnnotationComposer({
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

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get bytesReceived => $composableBuilder(
    column: $table.bytesReceived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DownloadTasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadTasksTable,
          DownloadTask,
          $$DownloadTasksTableFilterComposer,
          $$DownloadTasksTableOrderingComposer,
          $$DownloadTasksTableAnnotationComposer,
          $$DownloadTasksTableCreateCompanionBuilder,
          $$DownloadTasksTableUpdateCompanionBuilder,
          (
            DownloadTask,
            BaseReferences<_$AppDatabase, $DownloadTasksTable, DownloadTask>,
          ),
          DownloadTask,
          PrefetchHooks Function()
        > {
  $$DownloadTasksTableTableManager(_$AppDatabase db, $DownloadTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> videoId = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> bytesReceived = const Value.absent(),
                Value<int?> totalBytes = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadTasksCompanion(
                id: id,
                videoId: videoId,
                url: url,
                status: status,
                bytesReceived: bytesReceived,
                totalBytes: totalBytes,
                progress: progress,
                attempts: attempts,
                errorMessage: errorMessage,
                filePath: filePath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String videoId,
                required String url,
                required String status,
                Value<int> bytesReceived = const Value.absent(),
                Value<int?> totalBytes = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadTasksCompanion.insert(
                id: id,
                videoId: videoId,
                url: url,
                status: status,
                bytesReceived: bytesReceived,
                totalBytes: totalBytes,
                progress: progress,
                attempts: attempts,
                errorMessage: errorMessage,
                filePath: filePath,
                createdAt: createdAt,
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

typedef $$DownloadTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadTasksTable,
      DownloadTask,
      $$DownloadTasksTableFilterComposer,
      $$DownloadTasksTableOrderingComposer,
      $$DownloadTasksTableAnnotationComposer,
      $$DownloadTasksTableCreateCompanionBuilder,
      $$DownloadTasksTableUpdateCompanionBuilder,
      (
        DownloadTask,
        BaseReferences<_$AppDatabase, $DownloadTasksTable, DownloadTask>,
      ),
      DownloadTask,
      PrefetchHooks Function()
    >;
typedef $$ChildProfilesTableCreateCompanionBuilder =
    ChildProfilesCompanion Function({
      required String id,
      required String name,
      Value<String> avatarKey,
      Value<bool> isDefault,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ChildProfilesTableUpdateCompanionBuilder =
    ChildProfilesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> avatarKey,
      Value<bool> isDefault,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ChildProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ChildProfilesTable> {
  $$ChildProfilesTableFilterComposer({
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

  ColumnFilters<String> get avatarKey => $composableBuilder(
    column: $table.avatarKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChildProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChildProfilesTable> {
  $$ChildProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get avatarKey => $composableBuilder(
    column: $table.avatarKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChildProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChildProfilesTable> {
  $$ChildProfilesTableAnnotationComposer({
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

  GeneratedColumn<String> get avatarKey =>
      $composableBuilder(column: $table.avatarKey, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChildProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChildProfilesTable,
          ChildProfileRow,
          $$ChildProfilesTableFilterComposer,
          $$ChildProfilesTableOrderingComposer,
          $$ChildProfilesTableAnnotationComposer,
          $$ChildProfilesTableCreateCompanionBuilder,
          $$ChildProfilesTableUpdateCompanionBuilder,
          (
            ChildProfileRow,
            BaseReferences<_$AppDatabase, $ChildProfilesTable, ChildProfileRow>,
          ),
          ChildProfileRow,
          PrefetchHooks Function()
        > {
  $$ChildProfilesTableTableManager(_$AppDatabase db, $ChildProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChildProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChildProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChildProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> avatarKey = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildProfilesCompanion(
                id: id,
                name: name,
                avatarKey: avatarKey,
                isDefault: isDefault,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> avatarKey = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildProfilesCompanion.insert(
                id: id,
                name: name,
                avatarKey: avatarKey,
                isDefault: isDefault,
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

typedef $$ChildProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChildProfilesTable,
      ChildProfileRow,
      $$ChildProfilesTableFilterComposer,
      $$ChildProfilesTableOrderingComposer,
      $$ChildProfilesTableAnnotationComposer,
      $$ChildProfilesTableCreateCompanionBuilder,
      $$ChildProfilesTableUpdateCompanionBuilder,
      (
        ChildProfileRow,
        BaseReferences<_$AppDatabase, $ChildProfilesTable, ChildProfileRow>,
      ),
      ChildProfileRow,
      PrefetchHooks Function()
    >;
typedef $$WatchEventsTableCreateCompanionBuilder =
    WatchEventsCompanion Function({
      Value<int> id,
      required String videoId,
      required String profileId,
      required String categoryId,
      required String videoTitle,
      required DateTime watchedAt,
      required int watchedMs,
      Value<bool> completed,
    });
typedef $$WatchEventsTableUpdateCompanionBuilder =
    WatchEventsCompanion Function({
      Value<int> id,
      Value<String> videoId,
      Value<String> profileId,
      Value<String> categoryId,
      Value<String> videoTitle,
      Value<DateTime> watchedAt,
      Value<int> watchedMs,
      Value<bool> completed,
    });

class $$WatchEventsTableFilterComposer
    extends Composer<_$AppDatabase, $WatchEventsTable> {
  $$WatchEventsTableFilterComposer({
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

  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoTitle => $composableBuilder(
    column: $table.videoTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get watchedMs => $composableBuilder(
    column: $table.watchedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchEventsTable> {
  $$WatchEventsTableOrderingComposer({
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

  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoTitle => $composableBuilder(
    column: $table.videoTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get watchedMs => $composableBuilder(
    column: $table.watchedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchEventsTable> {
  $$WatchEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get videoTitle => $composableBuilder(
    column: $table.videoTitle,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get watchedAt =>
      $composableBuilder(column: $table.watchedAt, builder: (column) => column);

  GeneratedColumn<int> get watchedMs =>
      $composableBuilder(column: $table.watchedMs, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);
}

class $$WatchEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchEventsTable,
          WatchEvent,
          $$WatchEventsTableFilterComposer,
          $$WatchEventsTableOrderingComposer,
          $$WatchEventsTableAnnotationComposer,
          $$WatchEventsTableCreateCompanionBuilder,
          $$WatchEventsTableUpdateCompanionBuilder,
          (
            WatchEvent,
            BaseReferences<_$AppDatabase, $WatchEventsTable, WatchEvent>,
          ),
          WatchEvent,
          PrefetchHooks Function()
        > {
  $$WatchEventsTableTableManager(_$AppDatabase db, $WatchEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> videoId = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> videoTitle = const Value.absent(),
                Value<DateTime> watchedAt = const Value.absent(),
                Value<int> watchedMs = const Value.absent(),
                Value<bool> completed = const Value.absent(),
              }) => WatchEventsCompanion(
                id: id,
                videoId: videoId,
                profileId: profileId,
                categoryId: categoryId,
                videoTitle: videoTitle,
                watchedAt: watchedAt,
                watchedMs: watchedMs,
                completed: completed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String videoId,
                required String profileId,
                required String categoryId,
                required String videoTitle,
                required DateTime watchedAt,
                required int watchedMs,
                Value<bool> completed = const Value.absent(),
              }) => WatchEventsCompanion.insert(
                id: id,
                videoId: videoId,
                profileId: profileId,
                categoryId: categoryId,
                videoTitle: videoTitle,
                watchedAt: watchedAt,
                watchedMs: watchedMs,
                completed: completed,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchEventsTable,
      WatchEvent,
      $$WatchEventsTableFilterComposer,
      $$WatchEventsTableOrderingComposer,
      $$WatchEventsTableAnnotationComposer,
      $$WatchEventsTableCreateCompanionBuilder,
      $$WatchEventsTableUpdateCompanionBuilder,
      (
        WatchEvent,
        BaseReferences<_$AppDatabase, $WatchEventsTable, WatchEvent>,
      ),
      WatchEvent,
      PrefetchHooks Function()
    >;
typedef $$KidsSessionsTableCreateCompanionBuilder =
    KidsSessionsCompanion Function({
      Value<int> id,
      required String profileId,
      required DateTime startedAt,
      required int plannedMinutes,
      Value<DateTime?> endedAt,
    });
typedef $$KidsSessionsTableUpdateCompanionBuilder =
    KidsSessionsCompanion Function({
      Value<int> id,
      Value<String> profileId,
      Value<DateTime> startedAt,
      Value<int> plannedMinutes,
      Value<DateTime?> endedAt,
    });

class $$KidsSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $KidsSessionsTable> {
  $$KidsSessionsTableFilterComposer({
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

  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedMinutes => $composableBuilder(
    column: $table.plannedMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KidsSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $KidsSessionsTable> {
  $$KidsSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedMinutes => $composableBuilder(
    column: $table.plannedMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KidsSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KidsSessionsTable> {
  $$KidsSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get plannedMinutes => $composableBuilder(
    column: $table.plannedMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);
}

class $$KidsSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KidsSessionsTable,
          KidsSession,
          $$KidsSessionsTableFilterComposer,
          $$KidsSessionsTableOrderingComposer,
          $$KidsSessionsTableAnnotationComposer,
          $$KidsSessionsTableCreateCompanionBuilder,
          $$KidsSessionsTableUpdateCompanionBuilder,
          (
            KidsSession,
            BaseReferences<_$AppDatabase, $KidsSessionsTable, KidsSession>,
          ),
          KidsSession,
          PrefetchHooks Function()
        > {
  $$KidsSessionsTableTableManager(_$AppDatabase db, $KidsSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KidsSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KidsSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KidsSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> plannedMinutes = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
              }) => KidsSessionsCompanion(
                id: id,
                profileId: profileId,
                startedAt: startedAt,
                plannedMinutes: plannedMinutes,
                endedAt: endedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String profileId,
                required DateTime startedAt,
                required int plannedMinutes,
                Value<DateTime?> endedAt = const Value.absent(),
              }) => KidsSessionsCompanion.insert(
                id: id,
                profileId: profileId,
                startedAt: startedAt,
                plannedMinutes: plannedMinutes,
                endedAt: endedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KidsSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KidsSessionsTable,
      KidsSession,
      $$KidsSessionsTableFilterComposer,
      $$KidsSessionsTableOrderingComposer,
      $$KidsSessionsTableAnnotationComposer,
      $$KidsSessionsTableCreateCompanionBuilder,
      $$KidsSessionsTableUpdateCompanionBuilder,
      (
        KidsSession,
        BaseReferences<_$AppDatabase, $KidsSessionsTable, KidsSession>,
      ),
      KidsSession,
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
  $$DownloadTasksTableTableManager get downloadTasks =>
      $$DownloadTasksTableTableManager(_db, _db.downloadTasks);
  $$ChildProfilesTableTableManager get childProfiles =>
      $$ChildProfilesTableTableManager(_db, _db.childProfiles);
  $$WatchEventsTableTableManager get watchEvents =>
      $$WatchEventsTableTableManager(_db, _db.watchEvents);
  $$KidsSessionsTableTableManager get kidsSessions =>
      $$KidsSessionsTableTableManager(_db, _db.kidsSessions);
}

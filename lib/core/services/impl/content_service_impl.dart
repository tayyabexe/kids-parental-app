import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../database/app_database.dart';
import '../../native/native_bridge.dart';
import '../../storage/storage_service.dart';
import '../content_service.dart';
import '../models/billing.dart';
import '../models/errors.dart';
import '../models/storage_stats.dart';
import '../models/url_check_result.dart';
import '../models/video_item.dart';
import 'download_service_impl.dart';
import 'mappers.dart';
import 'media_picker.dart';
import 'premium_check.dart';
import 'url_probe.dart';
import 'url_rules.dart';

/// SHA-256 of a file, streamed, off the UI isolate.
Future<String> sha256OfFile(String path) => Isolate.run(() async {
      final digest = await sha256.bind(File(path).openRead()).first;
      return digest.toString();
    });

/// Real [ContentService]: Drift + app-private files + background downloads.
class ContentServiceImpl implements ContentService {
  ContentServiceImpl({
    required this._db,
    required this._storage,
    required this._probe,
    required this._bridge,
    required this._picker,
    required this._isPremium,
    DownloadServiceImpl? downloads,
    Future<String> Function(String path)? hasher,
    bool useIsolateHash = true,
  })  : _hash = hasher ?? (useIsolateHash ? sha256OfFile : _inlineHash) {
    if (downloads != null) attachDownloads(downloads);
  }

  final AppDatabase _db;
  final StorageService _storage;
  final UrlProbe _probe;
  final NativeBridge _bridge;
  final MediaPicker _picker;
  final PremiumCheck _isPremium;
  final Future<String> Function(String path) _hash;
  DownloadServiceImpl? _downloads;
  final Random _rand = Random.secure();

  static Future<String> _inlineHash(String path) async =>
      (await sha256.bind(File(path).openRead()).first).toString();

  /// Breaks the construction cycle with the download service.
  void attachDownloads(DownloadServiceImpl d) => _downloads = d;

  DownloadServiceImpl get _dl {
    final d = _downloads;
    if (d == null) throw StateError('Download service not attached');
    return d;
  }

  /// New id: letters and digits only (no underscore, so thumbnail names
  /// `<id>_<stamp>.jpg` can be mapped back to the video).
  String newVideoId() {
    final t = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final r = _rand.nextInt(1 << 30).toRadixString(36);
    return 'v$t$r';
  }

  // ---------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------

  @override
  Stream<List<VideoItem>> watchLibrary() => (_db.select(_db.videos)
        ..orderBy([(v) => OrderingTerm.desc(v.createdAt)]))
      .watch()
      .map((rows) => rows.map(videoFromRow).toList());

  @override
  Stream<VideoItem?> watchVideo(String videoId) =>
      (_db.select(_db.videos)..where((v) => v.id.equals(videoId)))
          .watchSingleOrNull()
          .map((r) => r == null ? null : videoFromRow(r));

  @override
  Future<VideoItem?> getVideo(String videoId) async {
    final r = await _db.videoDao.getVideoById(videoId);
    return r == null ? null : videoFromRow(r);
  }

  @override
  Stream<List<CategoryInfo>> watchCategories() => _db.categoryDao
      .watchAllCategories()
      .map((l) => l.map(categoryFromRow).toList());

  Future<int> _videoCount() async {
    final c = _db.videos.id.count();
    final row = await (_db.selectOnly(_db.videos)..addColumns([c])).getSingle();
    return row.read(c) ?? 0;
  }

  @override
  Future<VideoQuota> quota() async => VideoQuota(
      used: await _videoCount(),
      limit: _isPremium() ? null : FreeTierLimits.maxVideos);

  Future<int?> _freeBytes() async {
    final dir = await _storage.videosDirectory;
    return (await _bridge.getStorageSpace(dir.path))?.freeBytes;
  }

  // ---------------------------------------------------------------------
  // Add from URL
  // ---------------------------------------------------------------------

  Future<Video?> _videoBySource(String url) =>
      (_db.select(_db.videos)..where((v) => v.sourceUrl.equals(url)))
          .getSingleOrNull()
          .catchError((Object _) => null);

  @override
  Future<UrlCheckResult> checkUrl(String rawUrl) async {
    final parsed = UrlRules.parse(rawUrl);
    if (parsed.uri == null) return UrlCheckInvalid(reason: parsed.error!);
    final uri = parsed.uri!;
    if (UrlRules.isYouTube(uri)) {
      return const UrlCheckYouTube(
          explanation: UrlCheckYouTube.defaultExplanation);
    }
    final dup = await _videoBySource(uri.toString());
    if (dup != null) {
      return UrlCheckDuplicate(existingVideoId: dup.id, existingTitle: dup.title);
    }
    final q = await quota();
    if (!q.canAdd) return UrlCheckLimitReached(limit: q.limit!);

    final ProbeResponse res;
    try {
      res = await _probe.probe(uri);
    } on ProbeFailure catch (e) {
      return UrlCheckUnreachable(reason: e.reason, statusCode: e.statusCode);
    }
    // A redirect may land on YouTube (e.g. a short link).
    if (UrlRules.isYouTube(res.finalUri)) {
      return const UrlCheckYouTube(
          explanation: UrlCheckYouTube.defaultExplanation);
    }
    final mime = UrlRules.baseMime(res.contentType);
    final fileName = UrlRules.fileNameFromContentDisposition(res.contentDisposition);
    final nameUri = fileName != null ? Uri(path: '/$fileName') : res.finalUri;
    if (!UrlRules.isVideo(mime, nameUri) && !UrlRules.isVideo(mime, res.finalUri)) {
      return UrlCheckNotVideo(mimeType: mime);
    }
    if (res.finalUri.toString() != uri.toString()) {
      final dup2 = await _videoBySource(res.finalUri.toString());
      if (dup2 != null) {
        return UrlCheckDuplicate(
            existingVideoId: dup2.id, existingTitle: dup2.title);
      }
    }
    final size = res.contentLength;
    if (size != null && size > UrlRules.maxBytes) {
      return UrlCheckTooLarge(sizeBytes: size, maxBytes: UrlRules.maxBytes);
    }
    final free = await _freeBytes();
    if (size != null && free != null && size + UrlRules.safetyMarginBytes > free) {
      return UrlCheckInsufficientStorage(
          neededBytes: size + UrlRules.safetyMarginBytes, freeBytes: free);
    }
    return UrlCheckDirectMedia(
      // Keep the URL the parent pasted: signed redirect targets expire.
      url: uri.toString(),
      mimeType: UrlRules.mimeFor(mime, res.finalUri, fileName: fileName),
      sizeBytes: size,
      freeBytes: free,
      suggestedTitle: UrlRules.suggestTitle(res.finalUri, fileName: fileName),
      extension: UrlRules.extensionFor(mime, res.finalUri, fileName: fileName),
    );
  }

  Future<void> _checkCategory(String categoryId) async {
    if (categoryId == CategoryInfo.favoritesCategoryId ||
        await _db.categoryDao.getCategoryById(categoryId) == null) {
      throw const ValidationException('Pick a category.');
    }
  }

  @override
  Future<VideoItem> addFromUrl(UrlCheckDirectMedia checked,
      {String? title, String categoryId = 'educational'}) async {
    final q = await quota();
    if (!q.canAdd) throw FreeLimitReachedException(q.limit!);
    await _checkCategory(categoryId);
    final size = checked.sizeBytes;
    if (size != null) {
      final free = await _freeBytes();
      if (free != null && size + UrlRules.safetyMarginBytes > free) {
        throw InsufficientStorageException(
            neededBytes: size + UrlRules.safetyMarginBytes, freeBytes: free);
      }
    }
    final id = newVideoId();
    final name = (title == null || title.trim().isEmpty)
        ? checked.suggestedTitle
        : title.trim();
    final path =
        await _storage.resolveVideoFilePath(id, extension: checked.extension);
    await _db.videoDao.insertVideo(VideosCompanion.insert(
      id: id,
      title: name,
      sourceUrl: checked.url,
      sourceType: 'direct_${checked.extension}',
      categoryId: categoryId,
      downloadStatus: VideoDbStatus.queued,
      sourceKind: const Value('url'),
      mimeType: Value(checked.mimeType),
      fileSizeBytes: Value(BigInt.from(size ?? 0)),
      createdAt: Value(DateTime.now()),
    ));
    await _dl.enqueue(
      taskId: '${id}_1',
      videoId: id,
      url: checked.url,
      filePath: path,
      title: name,
      totalBytes: size,
    );
    return (await getVideo(id))!;
  }

  /// Download finalizer: checks the file, rejects duplicates by hash,
  /// reads duration, makes a thumbnail and marks the video ready.
  Future<String?> finalizeDownload(String videoId, String filePath, int bytes) =>
      _finalize(videoId, filePath);

  Future<String?> _finalize(String videoId, String filePath,
      {bool deleteOnDuplicate = true}) async {
    final file = File(filePath);
    if (!await file.exists() || await file.length() == 0) {
      return 'The downloaded file is missing or empty.';
    }
    final length = await file.length();
    String? hash;
    try {
      hash = await _hash(filePath);
    } catch (e) {
      debugPrint('Hashing failed: $e');
    }
    if (hash != null) {
      final dup = await (_db.select(_db.videos)
            ..where((v) => v.contentHash.equals(hash!) & v.id.equals(videoId).not()))
          .getSingleOrNull()
          .catchError((Object _) => null);
      if (dup != null) {
        if (deleteOnDuplicate) await _safeDelete(filePath);
        return 'This video is already saved as "${dup.title}".';
      }
    }
    final duration = await _bridge.getVideoDurationMs(filePath);
    final thumbPath = await _newThumbPath(videoId);
    final thumbOk = await _bridge.generateThumbnail(filePath, thumbPath);
    await (_db.update(_db.videos)..where((v) => v.id.equals(videoId))).write(
      VideosCompanion(
        downloadStatus: const Value(VideoDbStatus.ready),
        localFilePath: Value(filePath),
        fileSizeBytes: Value(BigInt.from(length)),
        durationMs: duration != null && duration > 0
            ? Value(BigInt.from(duration))
            : const Value.absent(),
        thumbnailPath: thumbOk && await File(thumbPath).exists()
            ? Value(thumbPath)
            : const Value.absent(),
        contentHash: Value(hash),
        errorMessage: const Value(null),
      ),
    );
    return null;
  }

  Future<String> _newThumbPath(String videoId) async {
    final dir = await _storage.thumbnailsDirectory;
    return p.join(dir.path, '${videoId}_${DateTime.now().millisecondsSinceEpoch}.jpg');
  }

  // ---------------------------------------------------------------------
  // Import from phone
  // ---------------------------------------------------------------------

  @override
  Future<List<VideoItem>> importFromDevice(
      {String categoryId = 'educational', bool allowMultiple = true}) async {
    await _checkCategory(categoryId);
    final q = await quota();
    if (!q.canAdd) throw FreeLimitReachedException(q.limit!);
    final picked = await _picker.pickVideos(allowMultiple: allowMultiple);
    if (picked.isEmpty) return const [];
    try {
      final q2 = await quota();
      if (q2.limit != null && q2.used + picked.length > q2.limit!) {
        throw FreeLimitReachedException(q2.limit!);
      }
      final needed = picked.fold<int>(0, (a, f) => a + f.size);
      final free = await _freeBytes();
      if (free != null && needed + UrlRules.safetyMarginBytes > free) {
        throw InsufficientStorageException(
            neededBytes: needed + UrlRules.safetyMarginBytes, freeBytes: free);
      }
      final imported = <VideoItem>[];
      for (final f in picked) {
        final v = await _importOne(f, categoryId);
        if (v != null) imported.add(v);
      }
      return imported;
    } finally {
      await _picker.clearTemporaryFiles();
    }
  }

  Future<VideoItem?> _importOne(PickedFile f, String categoryId) async {
    final id = newVideoId();
    final uri = Uri(path: '/${f.name}');
    final ext = UrlRules.extensionFor(null, uri, fileName: f.name);
    final dest = await _storage.resolveVideoFilePath(id, extension: ext);
    try {
      await File(f.path).copy(dest);
    } on FileSystemException catch (e) {
      await _safeDelete(dest);
      throw StorageOperationException('Could not copy "${f.name}": ${e.message}');
    }
    await _db.videoDao.insertVideo(VideosCompanion.insert(
      id: id,
      title: UrlRules.suggestTitle(uri, fileName: f.name),
      sourceUrl: f.name,
      sourceType: 'device_$ext',
      categoryId: categoryId,
      downloadStatus: VideoDbStatus.downloading,
      sourceKind: const Value('device'),
      mimeType: Value(UrlRules.videoExtensions[ext] ?? 'video/mp4'),
      fileSizeBytes: Value(BigInt.from(f.size)),
      createdAt: Value(DateTime.now()),
    ));
    final rejection = await _finalize(id, dest);
    if (rejection != null) {
      await _safeDelete(dest);
      await _db.videoDao.deleteVideo(id);
      return null;
    }
    return getVideo(id);
  }

  // ---------------------------------------------------------------------
  // Edit / delete
  // ---------------------------------------------------------------------

  Future<Video> _row(String id) async {
    final r = await _db.videoDao.getVideoById(id);
    if (r == null) throw const NotFoundException('Video');
    return r;
  }

  @override
  Future<VideoItem> updateMetadata(String videoId, VideoMetadataUpdate u) async {
    await _row(videoId);
    if (u.title != null && u.title!.trim().isEmpty) {
      throw const ValidationException('Give the video a name.');
    }
    if (u.title != null && u.title!.trim().length > 120) {
      throw const ValidationException('Keep the name under 120 letters.');
    }
    if (u.categoryId != null) await _checkCategory(u.categoryId!);
    await (_db.update(_db.videos)..where((v) => v.id.equals(videoId))).write(
      VideosCompanion(
        title: u.title == null ? const Value.absent() : Value(u.title!.trim()),
        categoryId: Value.absentIfNull(u.categoryId),
        isFavorite: Value.absentIfNull(u.isFavorite),
        isParentApproved: Value.absentIfNull(u.isApproved),
      ),
    );
    return (await getVideo(videoId))!;
  }

  @override
  Future<VideoItem> pickThumbnail(String videoId) async {
    final row = await _row(videoId);
    final picked = await _picker.pickImage();
    if (picked == null) return videoFromRow(row);
    try {
      final ext = p.extension(picked.name).toLowerCase();
      final dir = await _storage.thumbnailsDirectory;
      final dest = p.join(dir.path,
          '${videoId}_${DateTime.now().millisecondsSinceEpoch}${ext.isEmpty ? '.jpg' : ext}');
      await File(picked.path).copy(dest);
      await _replaceThumbnail(row, dest);
    } on FileSystemException catch (e) {
      throw StorageOperationException('Could not save the picture: ${e.message}');
    } finally {
      await _picker.clearTemporaryFiles();
    }
    return (await getVideo(videoId))!;
  }

  @override
  Future<VideoItem> regenerateThumbnail(String videoId,
      {double atFraction = 0.1}) async {
    final row = await _row(videoId);
    final src = row.localFilePath;
    if (src == null || !await File(src).exists()) {
      throw const StorageOperationException('The video file is missing.');
    }
    final dest = await _newThumbPath(videoId);
    final ok = await _bridge.generateThumbnail(src, dest,
        atFraction: atFraction.clamp(0.0, 1.0));
    if (!ok) {
      throw const StorageOperationException('Could not make a picture from this video.');
    }
    await _replaceThumbnail(row, dest);
    return (await getVideo(videoId))!;
  }

  Future<void> _replaceThumbnail(Video row, String dest) async {
    final old = row.thumbnailPath;
    await (_db.update(_db.videos)..where((v) => v.id.equals(row.id)))
        .write(VideosCompanion(thumbnailPath: Value(dest)));
    if (old != null && old != dest) await _safeDelete(old);
  }

  @override
  Future<void> deleteVideo(String videoId) async {
    final row = await _db.videoDao.getVideoById(videoId);
    if (row == null) return;
    await _downloads?.removeForVideo(videoId);
    if (row.localFilePath != null) await _safeDelete(row.localFilePath!);
    if (row.thumbnailPath != null) await _safeDelete(row.thumbnailPath!);
    await _deleteFilesFor(videoId);
    await _db.videoDao.deleteVideo(videoId);
  }

  Future<void> _deleteFilesFor(String videoId) async {
    for (final dir in [await _storage.videosDirectory, await _storage.thumbnailsDirectory]) {
      await for (final e in dir.list()) {
        if (e is File && _ownerId(e.path) == videoId) await _safeDelete(e.path);
      }
    }
  }

  static String _ownerId(String path) {
    final base = p.basenameWithoutExtension(path);
    final us = base.indexOf('_');
    return us < 0 ? base : base.substring(0, us);
  }

  Future<void> _safeDelete(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (e) {
      debugPrint('Could not delete $path: $e');
    }
  }

  @override
  Future<IntegrityReport> runIntegrityScan() async {
    final rows = await _db.videoDao.getAllVideos();
    final ids = rows.map((r) => r.id).toSet();
    final missing = <String>[];
    var checked = 0;
    for (final v in rows) {
      final s = v.downloadStatus;
      if (s != VideoDbStatus.ready && s != VideoDbStatus.missing) continue;
      checked++;
      final path = v.localFilePath;
      final ok = path != null &&
          await File(path).exists() &&
          await File(path).length() > 0;
      if (!ok) {
        missing.add(v.id);
        if (s != VideoDbStatus.missing) {
          await (_db.update(_db.videos)..where((x) => x.id.equals(v.id))).write(
              const VideosCompanion(
                  downloadStatus: Value(VideoDbStatus.missing),
                  errorMessage: Value('The video file is missing. Download it again or delete it.')));
        }
      } else if (s == VideoDbStatus.missing) {
        await (_db.update(_db.videos)..where((x) => x.id.equals(v.id))).write(
            const VideosCompanion(
                downloadStatus: Value(VideoDbStatus.ready),
                errorMessage: Value(null)));
      }
    }
    var orphans = 0;
    for (final dir in [await _storage.videosDirectory, await _storage.thumbnailsDirectory]) {
      await for (final e in dir.list()) {
        if (e is File && !ids.contains(_ownerId(e.path))) {
          await _safeDelete(e.path);
          orphans++;
        }
      }
    }
    return IntegrityReport(
        checked: checked, missingVideoIds: missing, orphanFilesDeleted: orphans);
  }

  @override
  Stream<StorageStats> watchStorageStats() => watchLibrary().asyncMap((list) async {
        final used = await _storage.getConsumedStorageBytes();
        final dir = await _storage.videosDirectory;
        final space = await _bridge.getStorageSpace(dir.path);
        return StorageStats(
          usedBytes: used,
          freeBytes: space?.freeBytes ?? 0,
          totalBytes: space?.totalBytes ?? 0,
          videoCount: list.length,
        );
      });

  // ---------------------------------------------------------------------
  // Categories (custom = Premium)
  // ---------------------------------------------------------------------

  void _requirePremium() {
    if (!_isPremium()) {
      throw const PremiumRequiredException(PremiumFeature.customCategories);
    }
  }

  @override
  Future<CategoryInfo> createCategory(String name,
      {String iconName = 'star_rounded'}) async {
    _requirePremium();
    final n = name.trim();
    if (n.isEmpty) throw const ValidationException('Give the category a name.');
    if (n.length > 30) {
      throw const ValidationException('Keep the name under 30 letters.');
    }
    final all = await _db.categoryDao.getAllCategories();
    if (all.any((c) => c.name.toLowerCase() == n.toLowerCase())) {
      throw const ValidationException('A category with this name exists.');
    }
    final id = 'c${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
    final order = all.fold<int>(0, (a, c) => max(a, c.sortOrder)) + 1;
    await _db.categoryDao.insertCategory(CategoriesCompanion.insert(
      id: id,
      name: n,
      iconName: iconName,
      sortOrder: Value(order),
      isDefault: const Value(false),
    ));
    return categoryFromRow((await _db.categoryDao.getCategoryById(id))!);
  }

  @override
  Future<void> renameCategory(String categoryId, String name) async {
    _requirePremium();
    final c = await _db.categoryDao.getCategoryById(categoryId);
    if (c == null) throw const NotFoundException('Category');
    if (c.isDefault) {
      throw const ValidationException('Built-in categories can\'t be renamed.');
    }
    final n = name.trim();
    if (n.isEmpty) throw const ValidationException('Give the category a name.');
    await _db.categoryDao.updateCategory(c.copyWith(name: n));
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    _requirePremium();
    final c = await _db.categoryDao.getCategoryById(categoryId);
    if (c == null) return;
    if (c.isDefault) {
      throw const ValidationException('Built-in categories can\'t be deleted.');
    }
    await _db.transaction(() async {
      await (_db.update(_db.videos)..where((v) => v.categoryId.equals(categoryId)))
          .write(const VideosCompanion(categoryId: Value('educational')));
      await _db.categoryDao.deleteCategory(categoryId);
    });
  }
}

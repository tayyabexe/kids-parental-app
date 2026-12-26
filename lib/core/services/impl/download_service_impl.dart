import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../database/app_database.dart';
import '../download_service.dart';
import '../models/download_item.dart';
import '../models/errors.dart';
import 'download_engine.dart';
import 'mappers.dart';

/// Called when a download finished and the file is in place. Returns an
/// error message if the file was rejected (e.g. duplicate), else null.
typedef DownloadFinalizer = Future<String?> Function(
    String videoId, String filePath, int bytes);

/// Maps engine states to DOWN-02 states (pure, unit-tested).
DownloadStatus mapEngineStatus(EngineStatus s) => switch (s) {
      EngineStatus.enqueued => DownloadStatus.queued,
      EngineStatus.running => DownloadStatus.downloading,
      EngineStatus.waitingToRetry => DownloadStatus.queued,
      EngineStatus.paused => DownloadStatus.paused,
      EngineStatus.complete => DownloadStatus.completed,
      EngineStatus.failed || EngineStatus.notFound => DownloadStatus.failed,
      EngineStatus.canceled => DownloadStatus.cancelled,
    };

/// Plain-language reason for a failed download (pure, unit-tested).
String failureMessage(EngineStatus s, {int? httpCode, String? error}) {
  if (s == EngineStatus.notFound || httpCode == 404 || httpCode == 410) {
    return 'The video was not found at this link any more.';
  }
  if (httpCode == 401 || httpCode == 403) {
    return 'The website does not allow downloading this file.';
  }
  if (httpCode != null && httpCode >= 500) {
    return 'The website had a problem. Try again later.';
  }
  final e = (error ?? '').toLowerCase();
  if (e.contains('space') || e.contains('enospc')) {
    return 'The phone ran out of space.';
  }
  return 'The download stopped. Check the internet connection and try again.';
}

/// [DownloadService] that mirrors engine state into the DownloadTasks table
/// (DATA-01) and keeps live progress in memory, persisting it every few
/// seconds so a restart shows the last known progress.
class DownloadServiceImpl implements DownloadService {
  DownloadServiceImpl({
    required this._db,
    required this._engine,
    required this._finalizer,
    DateTime Function()? clock,
    this.persistEvery = const Duration(seconds: 3),
  }) : _now = clock ?? DateTime.now {
    _sub = _engine.updates.listen((u) {
      _queue = _queue.then((_) => _handle(u)).catchError((Object e, StackTrace st) {
        debugPrint('Download update failed: $e');
      });
    });
  }

  final AppDatabase _db;
  final DownloadEngine _engine;
  final DownloadFinalizer _finalizer;
  final DateTime Function() _now;
  final Duration persistEvery;
  late final StreamSubscription<EngineUpdate> _sub;
  Future<void> _queue = Future.value();

  /// Live progress overlay: taskId -> (bytes, total, speed).
  final Map<String, ({int bytes, int? total, double? speed})> _live = {};
  final Map<String, DateTime> _lastPersist = {};
  final StreamController<void> _liveChanged =
      StreamController<void>.broadcast();

  /// Completes when all queued engine updates are applied (tests).
  Future<void> get settled async {
    Future<void> q;
    do {
      q = _queue;
      await Future<void>.delayed(Duration.zero);
      await q;
    } while (!identical(q, _queue));
  }

  // ---------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------

  Stream<List<DownloadItem>> _rows({bool activeOnly = false, String? videoId}) {
    final q = _db.select(_db.downloadTasks).join([
      leftOuterJoin(
          _db.videos, _db.videos.id.equalsExp(_db.downloadTasks.videoId)),
    ]);
    if (activeOnly) {
      q.where(_db.downloadTasks.status.isIn(['queued', 'downloading', 'paused']));
    }
    if (videoId != null) q.where(_db.downloadTasks.videoId.equals(videoId));
    q.orderBy([OrderingTerm.desc(_db.downloadTasks.createdAt)]);
    final dbStream = q.watch().map((rows) => [
          for (final r in rows)
            downloadFromRow(r.readTable(_db.downloadTasks),
                title: r.readTableOrNull(_db.videos)?.title)
        ]);
    return _withLive(dbStream);
  }

  Stream<List<DownloadItem>> _withLive(Stream<List<DownloadItem>> source) {
    late StreamController<List<DownloadItem>> out;
    List<DownloadItem>? last;
    StreamSubscription<List<DownloadItem>>? a;
    StreamSubscription<void>? b;
    void emit() {
      final l = last;
      if (l == null || out.isClosed) return;
      out.add([for (final d in l) _overlay(d)]);
    }

    out = StreamController<List<DownloadItem>>(
      onListen: () {
        a = source.listen((l) {
          last = l;
          emit();
        }, onError: out.addError);
        b = _liveChanged.stream.listen((_) => emit());
      },
      onCancel: () async {
        await a?.cancel();
        await b?.cancel();
      },
    );
    return out.stream;
  }

  DownloadItem _overlay(DownloadItem d) {
    final live = _live[d.taskId];
    if (live == null || d.status.isFinal) return d;
    return d.copyWith(
      bytesReceived: live.bytes,
      totalBytes: live.total ?? d.totalBytes,
      bytesPerSecond: live.speed,
      updatedAt: d.updatedAt,
    );
  }

  @override
  Stream<List<DownloadItem>> watchAll() => _rows();

  @override
  Stream<List<DownloadItem>> watchActive() => _rows(activeOnly: true);

  @override
  Stream<DownloadItem?> watchForVideo(String videoId) =>
      _rows(videoId: videoId).map((l) => l.isEmpty ? null : l.first);

  Future<DownloadTask> _get(String taskId) async {
    final row = await (_db.select(_db.downloadTasks)
          ..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (row == null) throw const NotFoundException('Download');
    return row;
  }

  // ---------------------------------------------------------------------
  // Commands
  // ---------------------------------------------------------------------

  /// Creates the task row and hands the download to the engine.
  Future<String> enqueue({
    required String taskId,
    required String videoId,
    required String url,
    required String filePath,
    required String title,
    int? totalBytes,
  }) async {
    final now = _now();
    await _db.into(_db.downloadTasks).insert(DownloadTasksCompanion.insert(
          id: taskId,
          videoId: videoId,
          url: url,
          status: DownloadStatus.queued.name,
          totalBytes: Value(totalBytes),
          filePath: Value(filePath),
          createdAt: Value(now),
          updatedAt: Value(now),
        ));
    final ok = await _engine.enqueue(EngineTask(
        taskId: taskId,
        url: url,
        filePath: filePath,
        displayName: title,
        videoId: videoId));
    if (!ok) {
      await _setStatus(taskId, videoId, DownloadStatus.failed,
          error: 'The download could not start. Try again.');
    }
    return taskId;
  }

  @override
  Future<void> pause(String taskId) async {
    final row = await _get(taskId);
    if (row.status != DownloadStatus.downloading.name &&
        row.status != DownloadStatus.queued.name) {
      return;
    }
    if (await _engine.pause(taskId)) {
      await _setStatus(taskId, row.videoId, DownloadStatus.paused);
    }
  }

  @override
  Future<void> resume(String taskId) async {
    final row = await _get(taskId);
    if (row.status != DownloadStatus.paused.name) return;
    if (await _engine.resume(taskId)) {
      await _setStatus(taskId, row.videoId, DownloadStatus.queued);
    } else {
      // The engine lost the partial file: start over as a retry.
      await _restart(row);
    }
  }

  @override
  Future<void> cancel(String taskId) async {
    final row = await _get(taskId);
    if (DownloadStatus.fromName(row.status).isFinal) return;
    await _engine.cancel(taskId);
    await _setStatus(taskId, row.videoId, DownloadStatus.cancelled,
        error: 'Download cancelled');
  }

  @override
  Future<void> retry(String taskId) async {
    final row = await _get(taskId);
    final s = DownloadStatus.fromName(row.status);
    if (s != DownloadStatus.failed && s != DownloadStatus.cancelled) return;
    await _restart(row);
  }

  Future<void> _restart(DownloadTask row) async {
    final newId = '${row.videoId}_${_now().microsecondsSinceEpoch}';
    final video = await (_db.select(_db.videos)
          ..where((v) => v.id.equals(row.videoId)))
        .getSingleOrNull();
    if (video == null || row.filePath == null) {
      throw const NotFoundException('Video');
    }
    await _db.transaction(() async {
      await (_db.delete(_db.downloadTasks)..where((t) => t.id.equals(row.id)))
          .go();
      await _db.into(_db.downloadTasks).insert(DownloadTasksCompanion.insert(
            id: newId,
            videoId: row.videoId,
            url: row.url,
            status: DownloadStatus.queued.name,
            totalBytes: Value(row.totalBytes),
            filePath: Value(row.filePath),
            attempts: Value(row.attempts + 1),
            createdAt: Value(row.createdAt),
            updatedAt: Value(_now()),
          ));
      await _setVideoStatus(row.videoId, VideoDbStatus.queued, clearError: true);
    });
    _live.remove(row.id);
    final ok = await _engine.enqueue(EngineTask(
        taskId: newId,
        url: row.url,
        filePath: row.filePath!,
        displayName: video.title,
        videoId: row.videoId));
    if (!ok) {
      await _setStatus(newId, row.videoId, DownloadStatus.failed,
          error: 'The download could not start. Try again.');
    }
  }

  /// Cancels any task for a video and removes its rows (video delete).
  Future<void> removeForVideo(String videoId) async {
    final rows = await (_db.select(_db.downloadTasks)
          ..where((t) => t.videoId.equals(videoId)))
        .get();
    for (final r in rows) {
      if (!DownloadStatus.fromName(r.status).isFinal) {
        await _engine.cancel(r.id);
      }
      _live.remove(r.id);
    }
    await (_db.delete(_db.downloadTasks)..where((t) => t.videoId.equals(videoId)))
        .go();
  }

  @override
  Future<void> initialize() => _engine.initialize();

  @override
  Future<bool> ensureNotificationPermission() =>
      _engine.ensureNotificationPermission();

  // ---------------------------------------------------------------------
  // Engine updates
  // ---------------------------------------------------------------------

  Future<void> _handle(EngineUpdate u) async {
    final row = await (_db.select(_db.downloadTasks)
          ..where((t) => t.id.equals(u.taskId)))
        .getSingleOrNull();
    if (row == null) return; // deleted video or foreign task
    switch (u) {
      case EngineProgressUpdate(:final progress, :final expectedBytes, :final bytesPerSecond):
        final total = expectedBytes ?? row.totalBytes;
        final bytes = total == null ? 0 : (progress * total).round();
        _live[u.taskId] = (bytes: bytes, total: total, speed: bytesPerSecond);
        _liveChanged.add(null);
        final last = _lastPersist[u.taskId];
        final now = _now();
        final becameRunning = row.status == DownloadStatus.queued.name;
        if (becameRunning || last == null || now.difference(last) >= persistEvery) {
          _lastPersist[u.taskId] = now;
          await (_db.update(_db.downloadTasks)..where((t) => t.id.equals(u.taskId)))
              .write(DownloadTasksCompanion(
            bytesReceived: Value(bytes),
            totalBytes: Value(total),
            progress: Value(progress),
            status: becameRunning
                ? Value(DownloadStatus.downloading.name)
                : const Value.absent(),
            updatedAt: Value(now),
          ));
          if (becameRunning) {
            await _setVideoStatus(row.videoId, VideoDbStatus.downloading);
          }
        }
      case EngineStatusUpdate(:final status, :final httpCode, :final error):
        final mapped = mapEngineStatus(status);
        if (status == EngineStatus.complete) {
          final bytes = _live[u.taskId]?.total ?? row.totalBytes ?? 0;
          _live.remove(u.taskId);
          final rejection = row.filePath == null
              ? 'The downloaded file is missing.'
              : await _finalizer(row.videoId, row.filePath!, bytes);
          if (rejection != null) {
            await _setStatus(u.taskId, row.videoId, DownloadStatus.failed,
                error: rejection);
          } else {
            await (_db.update(_db.downloadTasks)
                  ..where((t) => t.id.equals(u.taskId)))
                .write(DownloadTasksCompanion(
              status: Value(DownloadStatus.completed.name),
              progress: const Value(1),
              bytesReceived: Value(bytes),
              errorMessage: const Value(null),
              updatedAt: Value(_now()),
            ));
          }
          _liveChanged.add(null);
          return;
        }
        if (mapped == DownloadStatus.failed) {
          _live.remove(u.taskId);
          await _setStatus(u.taskId, row.videoId, mapped,
              error: failureMessage(status, httpCode: httpCode, error: error));
          return;
        }
        if (mapped == DownloadStatus.cancelled) {
          _live.remove(u.taskId);
          await _setStatus(u.taskId, row.videoId, mapped,
              error: 'Download cancelled');
          return;
        }
        if (status == EngineStatus.waitingToRetry) {
          await (_db.update(_db.downloadTasks)..where((t) => t.id.equals(u.taskId)))
              .write(DownloadTasksCompanion(
            status: Value(DownloadStatus.queued.name),
            attempts: Value(row.attempts + 1),
            errorMessage: const Value('Connection lost. Trying again soon.'),
            updatedAt: Value(_now()),
          ));
          _liveChanged.add(null);
          return;
        }
        await _setStatus(u.taskId, row.videoId, mapped);
    }
  }

  Future<void> _setStatus(String taskId, String videoId, DownloadStatus s,
      {String? error}) async {
    await (_db.update(_db.downloadTasks)..where((t) => t.id.equals(taskId)))
        .write(DownloadTasksCompanion(
      status: Value(s.name),
      errorMessage: Value(error),
      updatedAt: Value(_now()),
    ));
    final videoStatus = switch (s) {
      DownloadStatus.queued => VideoDbStatus.queued,
      DownloadStatus.downloading || DownloadStatus.paused => VideoDbStatus.downloading,
      DownloadStatus.completed => null,
      DownloadStatus.failed || DownloadStatus.cancelled => VideoDbStatus.failed,
    };
    if (videoStatus != null) {
      await _setVideoStatus(videoId, videoStatus, error: error, clearError: error == null);
    }
    _liveChanged.add(null);
  }

  Future<void> _setVideoStatus(String videoId, String status,
      {String? error, bool clearError = false}) async {
    await (_db.update(_db.videos)..where((v) => v.id.equals(videoId))).write(
      VideosCompanion(
        downloadStatus: Value(status),
        errorMessage: error != null
            ? Value(error)
            : (clearError ? const Value(null) : const Value.absent()),
      ),
    );
  }

  Future<void> dispose() async {
    await _sub.cancel();
    await _liveChanged.close();
  }
}

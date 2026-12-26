import 'dart:async';

import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:flutter/foundation.dart';

/// Engine-level task description (independent of the plugin).
class EngineTask {
  const EngineTask({
    required this.taskId,
    required this.url,
    required this.filePath,
    required this.displayName,
    required this.videoId,
  });
  final String taskId;
  final String url;

  /// Absolute target path.
  final String filePath;
  final String displayName;
  final String videoId;
}

enum EngineStatus {
  enqueued,
  running,
  waitingToRetry,
  paused,
  complete,
  failed,
  notFound,
  canceled,
}

@immutable
sealed class EngineUpdate {
  const EngineUpdate(this.taskId);
  final String taskId;
}

class EngineStatusUpdate extends EngineUpdate {
  const EngineStatusUpdate(super.taskId, this.status,
      {this.error, this.httpCode});
  final EngineStatus status;
  final String? error;
  final int? httpCode;
}

class EngineProgressUpdate extends EngineUpdate {
  const EngineProgressUpdate(super.taskId, this.progress,
      {this.expectedBytes, this.bytesPerSecond});

  /// 0..1.
  final double progress;
  final int? expectedBytes;
  final double? bytesPerSecond;
}

/// The background download engine (WorkManager / UIDT on Android through
/// `background_downloader`), wrapped so the service is unit-testable.
abstract interface class DownloadEngine {
  /// Configures notifications and foreground mode, starts tracking and
  /// replays updates that happened while the app was closed.
  Future<void> initialize();
  Future<bool> enqueue(EngineTask task);
  Future<bool> pause(String taskId);
  Future<bool> resume(String taskId);
  Future<bool> cancel(String taskId);
  Stream<EngineUpdate> get updates;

  /// Asks for the Android 13+ notification permission. True if granted.
  Future<bool> ensureNotificationPermission();
}

/// [DownloadEngine] on top of `background_downloader`.
class BackgroundDownloaderEngine implements DownloadEngine {
  BackgroundDownloaderEngine({bd.FileDownloader? downloader})
      : _fd = downloader ?? bd.FileDownloader();

  final bd.FileDownloader _fd;
  final StreamController<EngineUpdate> _updates =
      StreamController<EngineUpdate>.broadcast();
  StreamSubscription<bd.TaskUpdate>? _sub;
  bool _initialized = false;

  static const String group = 'videos';

  @override
  Stream<EngineUpdate> get updates => _updates.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _sub = _fd.updates.listen(_onUpdate);
    await _fd.configure(androidConfig: [
      // Long videos: run as a dataSync foreground service so Android does
      // not stop the download after 9 minutes (DOWN-01/04).
      (bd.Config.runInForeground, bd.Config.always),
    ]);
    _fd.configureNotificationForGroup(
      group,
      running: const bd.TaskNotification(
          'Downloading {displayName}', '{progress} · {networkSpeed}'),
      complete: const bd.TaskNotification(
          'Cartoon downloaded successfully. Ready to watch!', '{displayName}'),
      error: const bd.TaskNotification(
          'Download failed', '{displayName}. Open the app to try again.'),
      paused: const bd.TaskNotification('Download paused', '{displayName}'),
      progressBar: true,
      tapOpensFile: false,
    );
    await _fd.start(autoCleanDatabase: true);
  }

  void _onUpdate(bd.TaskUpdate u) {
    switch (u) {
      case bd.TaskStatusUpdate(:final task, :final status):
        _updates.add(EngineStatusUpdate(
          task.taskId,
          _mapStatus(status),
          error: u.exception?.description,
          httpCode: u.responseStatusCode,
        ));
      case bd.TaskProgressUpdate(:final task, :final progress):
        if (progress < 0) return; // status updates carry the meaning
        _updates.add(EngineProgressUpdate(
          task.taskId,
          progress,
          expectedBytes: u.hasExpectedFileSize ? u.expectedFileSize : null,
          bytesPerSecond:
              u.hasNetworkSpeed ? u.networkSpeed * 1000 * 1000 : null,
        ));
    }
  }

  static EngineStatus _mapStatus(bd.TaskStatus s) => switch (s) {
        bd.TaskStatus.enqueued => EngineStatus.enqueued,
        bd.TaskStatus.running => EngineStatus.running,
        bd.TaskStatus.waitingToRetry => EngineStatus.waitingToRetry,
        bd.TaskStatus.paused => EngineStatus.paused,
        bd.TaskStatus.complete => EngineStatus.complete,
        bd.TaskStatus.failed => EngineStatus.failed,
        bd.TaskStatus.notFound => EngineStatus.notFound,
        bd.TaskStatus.canceled => EngineStatus.canceled,
      };

  @override
  Future<bool> enqueue(EngineTask t) async {
    final (base, dir, name) = await bd.Task.split(filePath: t.filePath);
    final task = bd.DownloadTask(
      taskId: t.taskId,
      url: t.url,
      filename: name,
      directory: dir,
      baseDirectory: base,
      group: group,
      updates: bd.Updates.statusAndProgress,
      retries: 5, // exponential backoff (DOWN-03)
      allowPause: true, // resume after network loss
      priority: 0, // user-initiated (UIDT on Android 14+)
      displayName: t.displayName,
      metaData: t.videoId,
      requiresWiFi: false,
    );
    return _fd.enqueue(task);
  }

  Future<bd.Task?> _task(String id) => _fd.taskForId(id);

  @override
  Future<bool> pause(String taskId) async {
    final t = await _task(taskId);
    return t is bd.DownloadTask ? _fd.pause(t) : false;
  }

  @override
  Future<bool> resume(String taskId) async {
    final t = await _task(taskId) ??
        (await _fd.database.recordForId(taskId))?.task;
    return t is bd.DownloadTask ? _fd.resume(t) : false;
  }

  @override
  Future<bool> cancel(String taskId) => _fd.cancelTaskWithId(taskId);

  @override
  Future<bool> ensureNotificationPermission() async {
    const type = bd.PermissionType.notifications;
    var status = await _fd.permissions.status(type);
    if (status != bd.PermissionStatus.granted) {
      status = await _fd.permissions.request(type);
    }
    return status == bd.PermissionStatus.granted;
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    await _updates.close();
  }
}

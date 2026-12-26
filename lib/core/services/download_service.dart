import 'models/download_item.dart';

/// Background downloads (DOWN-01..05). Downloads run in Android WorkManager
/// (through `background_downloader`) and survive the app being closed.
abstract interface class DownloadService {
  /// Every task, newest first, live progress (about every 0.5 s).
  Stream<List<DownloadItem>> watchAll();

  /// Only queued / downloading / paused tasks.
  Stream<List<DownloadItem>> watchActive();

  /// The latest task for one video, or null.
  Stream<DownloadItem?> watchForVideo(String videoId);

  Future<void> pause(String taskId);
  Future<void> resume(String taskId);

  /// Cancels and keeps the video row as failed so the parent can retry or
  /// delete it.
  Future<void> cancel(String taskId);

  /// Starts a failed / cancelled task again (new attempt).
  Future<void> retry(String taskId);

  /// Asks for the Android 13+ notification permission (progress and "ready
  /// to watch" notifications). Call from a parent screen after explaining
  /// why. Returns true if granted (always true below Android 13).
  Future<bool> ensureNotificationPermission();

  /// Called once at startup: reconnects to tasks that ran while the app was
  /// closed and applies their final states. Idempotent.
  Future<void> initialize();
}

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../database/app_database.dart';

class StorageIntegrityResult {
  final List<String> missingVideoIds;
  final List<String> intactVideoIds;

  const StorageIntegrityResult({
    required this.missingVideoIds,
    required this.intactVideoIds,
  });
}

class StorageService {
  Directory? _baseDir;

  StorageService([Directory? customBaseDir]) : _baseDir = customBaseDir;

  Future<Directory> get baseDirectory async {
    if (_baseDir != null) return _baseDir!;
    // Internal app-private storage (context.filesDir on Android). Unlike
    // getExternalFilesDir, other apps cannot read it on Android 8-9 even
    // with a storage permission (DATA-02, PLAY-05).
    final dir = await getApplicationSupportDirectory();
    _baseDir = dir;
    return _baseDir!;
  }

  Future<Directory> get videosDirectory async {
    final base = await baseDirectory;
    final dir = Directory(p.join(base.path, 'videos'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> get thumbnailsDirectory async {
    final base = await baseDirectory;
    final dir = Directory(p.join(base.path, 'thumbnails'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> get cacheDirectory async {
    final base = await baseDirectory;
    final dir = Directory(p.join(base.path, 'cache'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> resolveVideoFilePath(String videoId, {String extension = 'mp4'}) async {
    final vDir = await videosDirectory;
    return p.join(vDir.path, '$videoId.$extension');
  }

  Future<String> resolveThumbnailFilePath(String videoId, {String extension = 'jpg'}) async {
    final tDir = await thumbnailsDirectory;
    return p.join(tDir.path, '$videoId.$extension');
  }

  Future<void> deleteVideoFiles(String videoId) async {
    try {
      final vDir = await videosDirectory;
      final tDir = await thumbnailsDirectory;

      final vFiles = vDir.listSync().whereType<File>().where((f) => p.basenameWithoutExtension(f.path) == videoId);
      for (final f in vFiles) {
        if (await f.exists()) await f.delete();
      }

      final tFiles = tDir.listSync().whereType<File>().where((f) => p.basenameWithoutExtension(f.path) == videoId);
      for (final f in tFiles) {
        if (await f.exists()) await f.delete();
      }
    } catch (e) {
      debugPrint('Error deleting video files for $videoId: $e');
    }
  }

  /// Verifies that all completed videos exist physically on disk.
  Future<StorageIntegrityResult> verifyStorageIntegrity(List<Video> videos) async {
    final missing = <String>[];
    final intact = <String>[];

    for (final video in videos) {
      if (video.downloadStatus != 'completed') continue;

      if (video.localFilePath == null) {
        missing.add(video.id);
        continue;
      }

      final file = File(video.localFilePath!);
      if (await file.exists() && await file.length() > 0) {
        intact.add(video.id);
      } else {
        missing.add(video.id);
      }
    }

    return StorageIntegrityResult(
      missingVideoIds: missing,
      intactVideoIds: intact,
    );
  }

  /// Returns storage stats in bytes.
  Future<int> getConsumedStorageBytes() async {
    var total = 0;
    try {
      final vDir = await videosDirectory;
      if (await vDir.exists()) {
        for (final file in vDir.listSync(recursive: true).whereType<File>()) {
          total += await file.length();
        }
      }
      final tDir = await thumbnailsDirectory;
      if (await tDir.exists()) {
        for (final file in tDir.listSync(recursive: true).whereType<File>()) {
          total += await file.length();
        }
      }
    } catch (e) {
      debugPrint('Error computing consumed storage: $e');
    }
    return total;
  }
}


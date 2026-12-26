import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/storage/storage_service.dart';
import 'package:kids_cartoon_hub/core/database/app_database.dart';

void main() {
  late Directory tempDir;
  late StorageService storageService;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('storage_test_');
    storageService = StorageService(tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('StorageService Tests', () {
    test('Creates required subdirectories automatically', () async {
      final videosDir = await storageService.videosDirectory;
      final thumbsDir = await storageService.thumbnailsDirectory;
      final cacheDir = await storageService.cacheDirectory;

      expect(await videosDir.exists(), isTrue);
      expect(await thumbsDir.exists(), isTrue);
      expect(await cacheDir.exists(), isTrue);
    });

    test('Resolves video and thumbnail file paths correctly', () async {
      final vPath = await storageService.resolveVideoFilePath('video_123', extension: 'mp4');
      final tPath = await storageService.resolveThumbnailFilePath('video_123', extension: 'png');

      expect(vPath.endsWith('videos${Platform.pathSeparator}video_123.mp4'), isTrue);
      expect(tPath.endsWith('thumbnails${Platform.pathSeparator}video_123.png'), isTrue);
    });

    test('Detects missing and intact video files via verifyStorageIntegrity', () async {
      final intactPath = await storageService.resolveVideoFilePath('v_intact');
      final intactFile = File(intactPath);
      await intactFile.writeAsString('fake_mp4_bytes');

      final missingPath = await storageService.resolveVideoFilePath('v_missing');

      final videos = [
        Video(
          id: 'v_intact',
          title: 'Intact Video',
          sourceUrl: 'http://example.com/1.mp4',
          sourceType: 'direct_mp4',
          localFilePath: intactPath,
          thumbnailPath: null,
          durationMs: BigInt.from(10000),
          fileSizeBytes: BigInt.from(100),
          categoryId: 'animals',
          downloadStatus: 'completed',
          isParentApproved: true,
          isFavorite: false,
          watchCount: 0,
          lastWatchedAt: null,
          createdAt: DateTime.now(),
          sourceKind: 'url',
        ),
        Video(
          id: 'v_missing',
          title: 'Missing Video',
          sourceUrl: 'http://example.com/2.mp4',
          sourceType: 'direct_mp4',
          localFilePath: missingPath,
          thumbnailPath: null,
          durationMs: BigInt.from(10000),
          fileSizeBytes: BigInt.from(100),
          categoryId: 'animals',
          downloadStatus: 'completed',
          isParentApproved: true,
          isFavorite: false,
          watchCount: 0,
          lastWatchedAt: null,
          createdAt: DateTime.now(),
          sourceKind: 'url',
        ),
      ];

      final integrity = await storageService.verifyStorageIntegrity(videos);
      expect(integrity.intactVideoIds, contains('v_intact'));
      expect(integrity.missingVideoIds, contains('v_missing'));
    });

    test('Deletes video and thumbnail files on cleanup', () async {
      final vPath = await storageService.resolveVideoFilePath('del_123');
      final tPath = await storageService.resolveThumbnailFilePath('del_123');

      await File(vPath).writeAsString('bytes');
      await File(tPath).writeAsString('bytes');

      expect(await File(vPath).exists(), isTrue);
      expect(await File(tPath).exists(), isTrue);

      await storageService.deleteVideoFiles('del_123');

      expect(await File(vPath).exists(), isFalse);
      expect(await File(tPath).exists(), isFalse);
    });
  });
}


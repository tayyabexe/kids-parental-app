import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/database/app_database.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_native_bridge.dart';
import 'package:kids_cartoon_hub/core/services/impl/content_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/impl/download_engine.dart';
import 'package:kids_cartoon_hub/core/services/impl/download_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/impl/media_picker.dart';
import 'package:kids_cartoon_hub/core/services/impl/url_probe.dart';
import 'package:kids_cartoon_hub/core/services/impl/url_rules.dart';
import 'package:kids_cartoon_hub/core/services/models/download_item.dart';
import 'package:kids_cartoon_hub/core/services/models/errors.dart';
import 'package:kids_cartoon_hub/core/services/models/kiosk.dart';
import 'package:kids_cartoon_hub/core/services/models/url_check_result.dart';
import 'package:kids_cartoon_hub/core/services/models/video_item.dart';
import 'package:kids_cartoon_hub/core/storage/storage_service.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late Directory tmp;
  late HttpServer server;
  late String base;
  late FakeEngine engine;
  late FakePicker picker;
  late FakeNativeBridge bridge;
  late ContentServiceImpl content;
  late DownloadServiceImpl downloads;
  var premium = false;

  setUp(() async {
    premium = false;
    db = AppDatabase(NativeDatabase.memory());
    tmp = await Directory.systemTemp.createTemp('kch_');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = 'http://127.0.0.1:${server.port}';
    server.listen((req) async {
      final r = req.response;
      if (req.uri.path.endsWith('.mp4')) {
        r.headers.contentType = ContentType('video', 'mp4');
        r.headers.contentLength = req.uri.path.contains('big') ? 900 * 1024 * 1024 : 1000;
      } else if (req.uri.path == '/short') {
        r.statusCode = 301;
        r.headers.set('location', 'https://youtu.be/abc');
      } else if (req.uri.path == '/page') {
        r.headers.contentType = ContentType.html;
      } else {
        r.statusCode = 404;
      }
      await r.close();
    });
    engine = FakeEngine();
    picker = FakePicker();
    bridge = FakeNativeBridge(
        space: const StorageSpace(freeBytes: 500 * 1024 * 1024, totalBytes: 10 << 30));
    content = ContentServiceImpl(
      db: db,
      storage: StorageService(tmp),
      probe: UrlProbe(
          timeout: const Duration(seconds: 5), stopRedirectAt: UrlRules.isYouTube),
      bridge: bridge,
      picker: picker,
      isPremium: () => premium,
      useIsolateHash: false,
    );
    downloads = DownloadServiceImpl(
        db: db, engine: engine, finalizer: content.finalizeDownload);
    content.attachDownloads(downloads);
  });

  tearDown(() async {
    await downloads.dispose();
    await server.close(force: true);
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<UrlCheckDirectMedia> check(String path) async =>
      await content.checkUrl('$base$path') as UrlCheckDirectMedia;

  test('checkUrl: direct media details', () async {
    final r = await check('/cartoons/happy_bunny.mp4');
    expect(r.mimeType, 'video/mp4');
    expect(r.sizeBytes, 1000);
    expect(r.suggestedTitle, 'Happy bunny');
    expect(r.extension, 'mp4');
    expect(r.freeBytes, 500 * 1024 * 1024);
  });

  test('checkUrl: YouTube (direct and via redirect), html, 404, invalid', () async {
    expect(await content.checkUrl('https://youtube.com/shorts/x'), isA<UrlCheckYouTube>());
    expect(await content.checkUrl('$base/short'), isA<UrlCheckYouTube>());
    expect(await content.checkUrl('$base/page'), isA<UrlCheckNotVideo>());
    final nf = await content.checkUrl('$base/gone') as UrlCheckUnreachable;
    expect(nf.statusCode, 404);
    expect(await content.checkUrl('not a link'), isA<UrlCheckInvalid>());
  });

  test('checkUrl: insufficient storage', () async {
    expect(await content.checkUrl('$base/big.mp4'), isA<UrlCheckInsufficientStorage>());
  });

  test('add, download progress, complete -> ready with thumbnail and duration',
      () async {
    final r = await check('/a.mp4');
    final v = await content.addFromUrl(r, title: ' Bunny ', categoryId: 'animals');
    expect(v.status, VideoStatus.queued);
    expect(v.title, 'Bunny');
    expect(engine.enqueued.single.url, '$base/a.mp4');
    final task = engine.enqueued.single;
    expect(task.filePath, endsWith('${v.id}.mp4'));

    final seen = <DownloadStatus>[];
    final sub = downloads.watchForVideo(v.id).listen((d) {
      if (d != null) seen.add(d.status);
    });

    engine.emit(EngineStatusUpdate(task.taskId, EngineStatus.running));
    engine.emit(EngineProgressUpdate(task.taskId, 0.5, expectedBytes: 1000));
    await downloads.settled;
    await pumpEventQueue();
    final mid = await downloads.watchForVideo(v.id).first;
    expect(mid!.status, DownloadStatus.downloading);
    expect(mid.bytesReceived, 500);
    expect(mid.progress, 0.5);
    expect((await content.getVideo(v.id))!.status, VideoStatus.downloading);

    await engine.complete(task, List.filled(1000, 7));
    await downloads.settled;
    await pumpEventQueue();
    final done = (await content.getVideo(v.id))!;
    expect(done.status, VideoStatus.ready);
    expect(done.isPlayable, isTrue);
    expect(done.durationMs, 5 * 60 * 1000);
    expect(done.sizeBytes, 1000);
    expect(bridge.calls.any((c) => c.startsWith('generateThumbnail')), isTrue);
    final dl = await downloads.watchForVideo(v.id).first;
    expect(dl!.status, DownloadStatus.completed);
    expect(dl.progress, 1);
    expect(seen, contains(DownloadStatus.completed));
    await sub.cancel();
  });

  test('duplicate by URL and by file hash', () async {
    final r = await check('/a.mp4');
    final v1 = await content.addFromUrl(r);
    expect(await content.checkUrl('$base/a.mp4'), isA<UrlCheckDuplicate>());
    await engine.complete(engine.enqueued.last, List.filled(1000, 1));
    await downloads.settled;

    final v2 = await content.addFromUrl(await check('/b.mp4'));
    await engine.complete(engine.enqueued.last, List.filled(1000, 1));
    await downloads.settled;
    final dup = (await content.getVideo(v2.id))!;
    expect(dup.status, VideoStatus.failed);
    expect(dup.errorMessage, contains('already saved'));
    expect(File(engine.enqueued.last.filePath).existsSync(), isFalse);
    expect((await content.getVideo(v1.id))!.status, VideoStatus.ready);
  });

  test('failure, retry with new attempt, pause/resume, cancel', () async {
    final v = await content.addFromUrl(await check('/a.mp4'));
    final t = engine.enqueued.single;
    engine.emit(EngineStatusUpdate(t.taskId, EngineStatus.waitingToRetry));
    await downloads.settled;
    var d = (await downloads.watchForVideo(v.id).first)!;
    expect(d.status, DownloadStatus.queued);
    expect(d.attempts, 2);

    engine.emit(EngineStatusUpdate(t.taskId, EngineStatus.failed, httpCode: 403));
    await downloads.settled;
    d = (await downloads.watchForVideo(v.id).first)!;
    expect(d.status, DownloadStatus.failed);
    expect(d.errorMessage, contains('does not allow'));
    expect((await content.getVideo(v.id))!.status, VideoStatus.failed);

    await downloads.retry(d.taskId);
    expect(engine.enqueued, hasLength(2));
    d = (await downloads.watchForVideo(v.id).first)!;
    expect(d.status, DownloadStatus.queued);
    expect(d.attempts, 3);
    expect(d.taskId, engine.enqueued.last.taskId);

    engine.emit(EngineStatusUpdate(d.taskId, EngineStatus.running));
    await downloads.settled;
    await downloads.pause(d.taskId);
    expect((await downloads.watchForVideo(v.id).first)!.status, DownloadStatus.paused);
    await downloads.resume(d.taskId);
    expect(engine.resumed, [d.taskId]);
    await downloads.cancel(d.taskId);
    d = (await downloads.watchForVideo(v.id).first)!;
    expect(d.status, DownloadStatus.cancelled);
    expect(engine.cancelled, contains(d.taskId));
  });

  test('free tier limit: 10 videos', () async {
    for (var i = 0; i < 10; i++) {
      await db.videoDao.insertVideo(VideosCompanion.insert(
          id: 'x$i', title: 't', sourceUrl: 'u$i', sourceType: 's',
          categoryId: 'animals', downloadStatus: 'completed'));
    }
    expect(await content.checkUrl('$base/a.mp4'), isA<UrlCheckLimitReached>());
    expect((await content.quota()).canAdd, isFalse);
    premium = true;
    expect(await content.checkUrl('$base/a.mp4'), isA<UrlCheckDirectMedia>());
    expect((await content.quota()).limit, isNull);
  });

  test('delete removes file, thumbnail, rows and cancels download', () async {
    final v = await content.addFromUrl(await check('/a.mp4'));
    await engine.complete(engine.enqueued.single, List.filled(1000, 3));
    await downloads.settled;
    final ready = (await content.getVideo(v.id))!;
    final thumb = File('${tmp.path}/thumbnails/${v.id}_1.jpg')..createSync(recursive: true);
    await db.videoDao.recordWatchProgress(
        videoId: v.id, positionMs: 10, durationMs: 100, completed: false);
    await content.deleteVideo(v.id);
    expect(File(ready.localFilePath!).existsSync(), isFalse);
    expect(thumb.existsSync(), isFalse);
    expect(await content.getVideo(v.id), isNull);
    expect(await db.select(db.downloadTasks).get(), isEmpty);
    expect(await db.select(db.playbackHistory).get(), isEmpty);
  });

  test('integrity scan flags missing files, restores, removes orphans', () async {
    final v = await content.addFromUrl(await check('/a.mp4'));
    await engine.complete(engine.enqueued.single, List.filled(1000, 4));
    await downloads.settled;
    final path = (await content.getVideo(v.id))!.localFilePath!;
    final bytes = File(path).readAsBytesSync();
    File(path).deleteSync();
    File('${tmp.path}/videos/orphan.mp4').writeAsStringSync('x');
    var report = await content.runIntegrityScan();
    expect(report.missingVideoIds, [v.id]);
    expect(report.orphanFilesDeleted, 1);
    expect((await content.getVideo(v.id))!.status, VideoStatus.missing);
    File(path).writeAsBytesSync(bytes);
    report = await content.runIntegrityScan();
    expect(report.missingVideoIds, isEmpty);
    expect((await content.getVideo(v.id))!.status, VideoStatus.ready);
  });

  test('import from phone copies into app storage', () async {
    final src = File('${tmp.path}/picked_My_Video.mp4')..writeAsBytesSync(List.filled(64, 9));
    picker.videos = [PickedFile(path: src.path, name: 'My_Video.mp4', size: 64)];
    final list = await content.importFromDevice(categoryId: 'comedy');
    expect(list, hasLength(1));
    final v = list.single;
    expect(v.sourceKind, VideoSourceKind.device);
    expect(v.status, VideoStatus.ready);
    expect(v.title, 'My Video');
    expect(v.localFilePath, startsWith('${tmp.path}/videos/'));
    expect(File(v.localFilePath!).lengthSync(), 64);
    expect(picker.clears, 1);
    // same file again -> duplicate skipped
    expect(await content.importFromDevice(), isEmpty);
    expect((await content.quota()).used, 1);
  });

  test('metadata edit validation and categories', () async {
    final v = await content.addFromUrl(await check('/a.mp4'));
    final e = await content.updateMetadata(
        v.id, const VideoMetadataUpdate(title: 'New', categoryId: 'comedy', isFavorite: true));
    expect(e.title, 'New');
    expect(e.categoryId, 'comedy');
    expect(e.isFavorite, isTrue);
    await expectLater(() => content.updateMetadata(v.id, const VideoMetadataUpdate(title: ' ')),
        throwsA(isA<ValidationException>()));
    await expectLater(() => content.updateMetadata(v.id, const VideoMetadataUpdate(categoryId: 'nope')),
        throwsA(isA<ValidationException>()));
    await expectLater(() => content.createCategory('Dinos'), throwsA(isA<PremiumRequiredException>()));
    premium = true;
    final c = await content.createCategory('Dinos');
    await content.updateMetadata(v.id, VideoMetadataUpdate(categoryId: c.id));
    await content.deleteCategory(c.id);
    expect((await content.getVideo(v.id))!.categoryId, 'educational');
  });

  test('failureMessage mapping', () {
    expect(failureMessage(EngineStatus.notFound), contains('not found'));
    expect(failureMessage(EngineStatus.failed, httpCode: 503), contains('problem'));
    expect(failureMessage(EngineStatus.failed, error: 'ENOSPC'), contains('space'));
    expect(mapEngineStatus(EngineStatus.waitingToRetry), DownloadStatus.queued);
    expect(mapEngineStatus(EngineStatus.canceled), DownloadStatus.cancelled);
    expect(mapEngineStatus(EngineStatus.notFound), DownloadStatus.failed);
  });

  test('unused import guard', () => expect(const Value(1).present, isTrue));
}

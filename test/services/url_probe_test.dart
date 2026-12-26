import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/services/impl/url_probe.dart';

void main() {
  late HttpServer server;
  late String base;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = 'http://127.0.0.1:${server.port}';
    server.listen((req) async {
      final r = req.response;
      switch (req.uri.path) {
        case '/video.mp4':
          r.headers.contentType = ContentType('video', 'mp4');
          r.headers.contentLength = 1234567;
          r.headers.set('accept-ranges', 'bytes');
        case '/nohead.webm':
          if (req.method == 'HEAD') {
            r.statusCode = 405;
          } else {
            expect(req.headers.value('range'), 'bytes=0-0');
            r.statusCode = 206;
            r.headers.contentType = ContentType('video', 'webm');
            r.headers.set('content-range', 'bytes 0-0/5555');
            r.write('x');
          }
        case '/redirect':
          r.statusCode = 302;
          r.headers.set('location', '/video.mp4');
        case '/loop':
          r.statusCode = 302;
          r.headers.set('location', '/loop');
        case '/page':
          r.headers.contentType = ContentType.html;
          if (req.method == 'GET') r.write('<html></html>');
        case '/download':
          r.headers.contentType = ContentType('application', 'octet-stream');
          r.headers.set('content-disposition', 'attachment; filename="Bluey Ep1.mp4"');
          r.headers.contentLength = 42;
        default:
          r.statusCode = 404;
      }
      await r.close();
    });
  });

  tearDown(() => server.close(force: true));

  final probe = UrlProbe(timeout: const Duration(seconds: 5));

  test('HEAD with type and length', () async {
    final res = await probe.probe(Uri.parse('$base/video.mp4'));
    expect(res.statusCode, 200);
    expect(res.contentType, startsWith('video/mp4'));
    expect(res.contentLength, 1234567);
    expect(res.acceptsRanges, isTrue);
  });

  test('falls back to ranged GET when HEAD is refused', () async {
    final res = await probe.probe(Uri.parse('$base/nohead.webm'));
    expect(res.statusCode, 206);
    expect(res.contentLength, 5555);
    expect(res.contentType, 'video/webm');
  });

  test('follows redirects and reports the final URL', () async {
    final res = await probe.probe(Uri.parse('$base/redirect'));
    expect(res.finalUri.path, '/video.mp4');
    expect(res.contentLength, 1234567);
  });

  test('redirect loop fails cleanly', () async {
    expect(() => probe.probe(Uri.parse('$base/loop')), throwsA(isA<ProbeFailure>()));
  });

  test('404 gives a friendly reason and status', () async {
    try {
      await probe.probe(Uri.parse('$base/missing.mp4'));
      fail('expected failure');
    } on ProbeFailure catch (e) {
      expect(e.statusCode, 404);
      expect(e.reason, contains('not found'));
    }
  });

  test('content-disposition is passed through', () async {
    final res = await probe.probe(Uri.parse('$base/download'));
    expect(res.contentDisposition, contains('Bluey Ep1.mp4'));
  });

  test('unreachable host', () async {
    final port = server.port;
    await server.close(force: true);
    expect(() => probe.probe(Uri.parse('http://127.0.0.1:$port/v.mp4')),
        throwsA(isA<ProbeFailure>()));
  });
}

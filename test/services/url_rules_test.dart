import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/services/impl/url_rules.dart';

Uri u(String s) => Uri.parse(s);

void main() {
  group('parse', () {
    test('accepts http/https and bare hosts', () {
      expect(UrlRules.parse('https://a.com/v.mp4').uri, isNotNull);
      expect(UrlRules.parse('  http://a.com/v.mp4 ').uri, isNotNull);
      expect(UrlRules.parse('cdn.example.org/x.webm').uri!.scheme, 'https');
    });
    test('rejects bad input with a reason', () {
      for (final bad in ['', '   ', 'ftp://a.com/x.mp4', 'file:///sdcard/a.mp4',
          'javascript:alert(1)', 'https://', 'hello world', 'https://nodot/x.mp4']) {
        final r = UrlRules.parse(bad);
        expect(r.uri, isNull, reason: bad);
        expect(r.error, isNotEmpty);
      }
    });
  });

  group('YouTube detection (CONT-03)', () {
    const yt = [
      'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      'https://youtube.com/watch?v=abc',
      'https://m.youtube.com/watch?v=abc',
      'https://music.youtube.com/watch?v=abc',
      'https://youtu.be/dQw4w9WgXcQ',
      'https://www.youtube.com/shorts/abc123',
      'https://youtube.com/shorts/abc123?feature=share',
      'https://www.youtube-nocookie.com/embed/abc',
      'https://www.youtubekids.com/watch?v=abc',
      'https://YOUTUBE.COM/watch?v=abc',
      'https://www.youtube.com./watch?v=abc',
      'https://www.google.com/url?q=https://youtu.be/abc',
    ];
    for (final s in yt) {
      test(s, () => expect(UrlRules.isYouTube(UrlRules.parse(s).uri!), isTrue));
    }
    test('not YouTube', () {
      for (final s in [
        'https://example.com/youtube.mp4',
        'https://notyoutube.com/v.mp4',
        'https://youtube.com.evil.example/v.mp4',
        'https://vimeo.com/123',
      ]) {
        expect(UrlRules.isYouTube(u(s)), isFalse, reason: s);
      }
    });
  });

  test('extension and video type', () {
    expect(UrlRules.extensionOf(u('https://a.com/x/y.MP4?t=1')), 'mp4');
    expect(UrlRules.extensionOf(u('https://a.com/x/')), isNull);
    expect(UrlRules.isVideo('video/mp4', u('https://a.com/a')), isTrue);
    expect(UrlRules.isVideo('application/octet-stream', u('https://a.com/a.webm')), isTrue);
    expect(UrlRules.isVideo('application/octet-stream', u('https://a.com/a.zip')), isFalse);
    expect(UrlRules.isVideo('text/html', u('https://a.com/a.mp4')), isFalse);
    expect(UrlRules.isVideo(null, u('https://a.com/a.mkv')), isTrue);
    expect(UrlRules.extensionFor('video/webm', u('https://a.com/stream')), 'webm');
    expect(UrlRules.mimeFor('application/octet-stream', u('https://a.com/a.mov')),
        'video/quicktime');
  });

  test('Content-Disposition and titles', () {
    expect(UrlRules.fileNameFromContentDisposition('attachment; filename="My Cartoon.mp4"'),
        'My Cartoon.mp4');
    expect(UrlRules.fileNameFromContentDisposition(
            "attachment; filename*=UTF-8''Caf%C3%A9%20Song.webm"),
        'Café Song.webm');
    expect(UrlRules.fileNameFromContentDisposition('inline'), isNull);
    expect(UrlRules.suggestTitle(u('https://a.com/v/funny_cats-ep_02.mp4')),
        'Funny cats ep 02');
    expect(UrlRules.suggestTitle(u('https://a.com/'), fileName: 'peppa%20pig.mp4'),
        'Peppa pig');
    expect(UrlRules.suggestTitle(u('https://cdn.a.com/')), 'cdn.a.com');
    expect(UrlRules.totalFromContentRange('bytes 0-0/987654'), 987654);
    expect(UrlRules.totalFromContentRange('bytes 0-0/*'), isNull);
  });
}

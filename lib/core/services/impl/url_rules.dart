import 'dart:io' show HttpHeaders;

/// Pure (no network) link rules shared by the real and fake content
/// services: syntax validation, YouTube detection (CONT-03), media type and
/// title heuristics (CONT-02).
abstract final class UrlRules {
  /// Extensions we accept as direct video files.
  static const Map<String, String> videoExtensions = {
    'mp4': 'video/mp4',
    'm4v': 'video/x-m4v',
    'webm': 'video/webm',
    'mkv': 'video/x-matroska',
    'mov': 'video/quicktime',
    '3gp': 'video/3gpp',
    'ts': 'video/mp2t',
    'avi': 'video/x-msvideo',
  };

  /// Largest file we accept (4 GB).
  static const int maxBytes = 4 * 1024 * 1024 * 1024;

  /// Space kept free after a download (200 MB).
  static const int safetyMarginBytes = 200 * 1024 * 1024;

  static final Set<String> _youtubeHosts = {
    'youtube.com',
    'youtu.be',
    'youtube-nocookie.com',
    'youtubekids.com',
    'yt.be',
  };

  /// Parses and validates [raw]. Returns the URI or an error reason.
  static ({Uri? uri, String? error}) parse(String raw) {
    var text = raw.trim();
    if (text.isEmpty) return (uri: null, error: 'Paste a link first.');
    if (text.contains(RegExp(r'\s'))) {
      return (uri: null, error: 'A link can\'t contain spaces.');
    }
    // Accept "www.example.com/a.mp4" by assuming https.
    if (!text.contains('://')) text = 'https://$text';
    final uri = Uri.tryParse(text);
    if (uri == null) {
      return (uri: null, error: 'That doesn\'t look like a web link.');
    }
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') {
      return (uri: null, error: 'Only http and https links are supported.');
    }
    final host = uri.host;
    if (host.isEmpty ||
        !(host.contains('.') || host == 'localhost' || _isIpv6(host))) {
      return (uri: null, error: 'That link has no valid web address.');
    }
    return (uri: uri, error: null);
  }

  static bool _isIpv6(String host) => host.contains(':');

  /// YouTube, Shorts, youtu.be, m./music./www. subdomains, youtube-nocookie
  /// and YouTube Kids links.
  static bool isYouTube(Uri uri) {
    var host = uri.host.toLowerCase();
    if (host.endsWith('.')) host = host.substring(0, host.length - 1);
    for (final h in _youtubeHosts) {
      if (host == h || host.endsWith('.$h')) return true;
    }
    // Google redirect wrappers such as google.com/url?q=https://youtu.be/...
    final inner = uri.queryParameters['q'] ?? uri.queryParameters['url'];
    if (inner != null && inner != uri.toString()) {
      final parsed = Uri.tryParse(inner);
      if (parsed != null && parsed.host.isNotEmpty) return isYouTube(parsed);
    }
    return false;
  }

  /// Lower-case extension of the last path segment, without the dot.
  static String? extensionOf(Uri uri) {
    final segs = uri.pathSegments.where((s) => s.isNotEmpty);
    if (segs.isEmpty) return null;
    final last = segs.last;
    final dot = last.lastIndexOf('.');
    if (dot <= 0 || dot == last.length - 1) return null;
    return last.substring(dot + 1).toLowerCase();
  }

  /// Media type without parameters, lower-case.
  static String? baseMime(String? contentType) {
    if (contentType == null) return null;
    final m = contentType.split(';').first.trim().toLowerCase();
    return m.isEmpty ? null : m;
  }

  /// Whether a response with [mime] at [uri] is a video file.
  static bool isVideo(String? mime, Uri uri) {
    if (mime != null && mime.startsWith('video/')) return true;
    final ext = extensionOf(uri);
    final knownExt = ext != null && videoExtensions.containsKey(ext);
    // Many hosts serve files as octet-stream; trust a video extension then.
    if (mime == null ||
        mime == 'application/octet-stream' ||
        mime == 'binary/octet-stream' ||
        mime == 'application/x-download' ||
        mime == 'application/force-download') {
      return knownExt;
    }
    if (mime == 'application/mp4') return true;
    return false;
  }

  /// Picks a file extension for the saved file.
  static String extensionFor(String? mime, Uri uri, {String? fileName}) {
    final fromName = fileName == null ? null : _extOfName(fileName);
    if (fromName != null && videoExtensions.containsKey(fromName)) {
      return fromName;
    }
    final ext = extensionOf(uri);
    if (ext != null && videoExtensions.containsKey(ext)) return ext;
    if (mime != null) {
      for (final e in videoExtensions.entries) {
        if (e.value == mime) return e.key;
      }
      if (mime == 'application/mp4') return 'mp4';
    }
    return 'mp4';
  }

  static String? _extOfName(String name) {
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return null;
    return name.substring(dot + 1).toLowerCase();
  }

  /// MIME type to report when the server gave none or a generic one.
  static String mimeFor(String? mime, Uri uri, {String? fileName}) {
    if (mime != null && mime.startsWith('video/')) return mime;
    return videoExtensions[extensionFor(mime, uri, fileName: fileName)] ??
        'video/mp4';
  }

  /// File name from a Content-Disposition header (RFC 6266, incl. filename*).
  static String? fileNameFromContentDisposition(String? header) {
    if (header == null || header.isEmpty) return null;
    final star = RegExp(r"""filename\*\s*=\s*([^']*)'[^']*'([^;]+)""",
            caseSensitive: false)
        .firstMatch(header);
    if (star != null) {
      try {
        return Uri.decodeComponent(star.group(2)!.trim().replaceAll('"', ''));
      } catch (_) {/* fall through */}
    }
    final plain = RegExp(r'filename\s*=\s*("([^"]*)"|[^;]+)',
            caseSensitive: false)
        .firstMatch(header);
    if (plain != null) {
      final v = (plain.group(2) ?? plain.group(1) ?? '').trim();
      return v.isEmpty ? null : v;
    }
    return null;
  }

  /// A friendly title from a file name or URL: "my_cartoon-ep1.mp4" ->
  /// "My cartoon ep1".
  static String suggestTitle(Uri uri, {String? fileName}) {
    String? picked = fileName;
    if (picked == null || picked.isEmpty) {
      final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      picked = segs.isEmpty ? null : segs.last;
    }
    if (picked == null || picked.isEmpty) return uri.host;
    var base = picked;
    try {
      base = Uri.decodeComponent(base);
    } catch (_) {/* keep raw */}
    final dot = base.lastIndexOf('.');
    if (dot > 0) base = base.substring(0, dot);
    final cleaned = base
        .replaceAll(RegExp(r'[_\-.+]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return uri.host;
    final t = cleaned.length > 80 ? cleaned.substring(0, 80).trim() : cleaned;
    return t[0].toUpperCase() + t.substring(1);
  }

  /// Total size from a `Content-Range: bytes 0-0/12345` header.
  static int? totalFromContentRange(String? header) {
    if (header == null) return null;
    final m = RegExp(r'/\s*(\d+)\s*$').firstMatch(header);
    return m == null ? null : int.tryParse(m.group(1)!);
  }

  /// Header names used by the probe (exported for tests).
  static const String contentDisposition = 'content-disposition';
  static const String contentRange = HttpHeaders.contentRangeHeader;
}

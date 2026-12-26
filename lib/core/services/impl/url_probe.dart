import 'dart:async';
import 'dart:io';

import 'url_rules.dart';

/// What the server said about a link.
class ProbeResponse {
  const ProbeResponse({
    required this.finalUri,
    required this.statusCode,
    this.contentType,
    this.contentLength,
    this.contentDisposition,
    this.acceptsRanges = false,
  });
  final Uri finalUri;
  final int statusCode;
  final String? contentType;
  final int? contentLength;
  final String? contentDisposition;
  final bool acceptsRanges;
}

/// Network failure while probing, with a parent-friendly reason.
class ProbeFailure implements Exception {
  const ProbeFailure(this.reason, {this.statusCode});
  final String reason;
  final int? statusCode;
  @override
  String toString() => 'ProbeFailure($reason, $statusCode)';
}

/// Probes a URL with HEAD (following redirects) and falls back to a 1-byte
/// ranged GET when HEAD is refused or says nothing useful (CONT-02).
class UrlProbe {
  UrlProbe({
    HttpClient Function()? clientFactory,
    this.timeout = const Duration(seconds: 15),
    this.maxRedirects = 8,
    this.stopRedirectAt,
  }) : _clientFactory = clientFactory ?? HttpClient.new;

  /// When it returns true for a redirect target, the probe stops there
  /// without contacting it and returns that target as `finalUri` with the
  /// redirect status code (used to catch links that lead to YouTube).
  final bool Function(Uri)? stopRedirectAt;

  final HttpClient Function() _clientFactory;
  final Duration timeout;
  final int maxRedirects;

  static const String _userAgent = 'KidsCartoonHub/1.0 (Android)';

  Future<ProbeResponse> probe(Uri uri) async {
    final client = _clientFactory()
      ..connectionTimeout = timeout
      ..userAgent = _userAgent;
    try {
      ProbeResponse? head;
      try {
        head = await _request(client, 'HEAD', uri).timeout(timeout);
      } on ProbeFailure catch (e) {
        // Some servers refuse HEAD (405/403/501) but serve GET.
        if (e.statusCode == null) rethrow;
      }
      if (head != null && head.statusCode >= 300 && head.statusCode < 400) {
        return head; // stopped at a guarded redirect
      }
      final headUseful = head != null &&
          head.statusCode >= 200 &&
          head.statusCode < 300 &&
          head.contentType != null;
      if (headUseful) return head;
      final get = await _request(client, 'GET', head?.finalUri ?? uri,
              range: true)
          .timeout(timeout);
      return get;
    } on TimeoutException {
      throw const ProbeFailure(
          'The website took too long to answer. Try again later.');
    } on SocketException {
      throw const ProbeFailure(
          'The website could not be reached. Check the link and your internet connection.');
    } on HandshakeException {
      throw const ProbeFailure(
          'The website\'s security certificate is not valid.');
    } on HttpException {
      throw const ProbeFailure('The website sent a broken answer.');
    } finally {
      client.close(force: true);
    }
  }

  Future<ProbeResponse> _request(HttpClient client, String method, Uri start,
      {bool range = false}) async {
    var uri = start;
    for (var hop = 0; hop <= maxRedirects; hop++) {
      final req = await client.openUrl(method, uri);
      req.followRedirects = false;
      if (range) req.headers.set(HttpHeaders.rangeHeader, 'bytes=0-0');
      final res = await req.close();
      // Never read a body: drain at most what is already buffered.
      unawaited(res.drain<void>().catchError((_) {}));
      if (res.isRedirect ||
          (res.statusCode >= 300 &&
              res.statusCode < 400 &&
              res.headers.value(HttpHeaders.locationHeader) != null)) {
        final loc = res.headers.value(HttpHeaders.locationHeader);
        if (loc == null) break;
        final next = uri.resolve(loc);
        if (next.scheme != 'http' && next.scheme != 'https') {
          throw const ProbeFailure('The link redirects somewhere unsupported.');
        }
        if (stopRedirectAt?.call(next) ?? false) {
          return ProbeResponse(finalUri: next, statusCode: res.statusCode);
        }
        uri = next;
        continue;
      }
      if (res.statusCode >= 400) {
        throw ProbeFailure(_statusReason(res.statusCode),
            statusCode: res.statusCode);
      }
      int? length;
      if (res.statusCode == HttpStatus.partialContent) {
        length = UrlRules.totalFromContentRange(
            res.headers.value(HttpHeaders.contentRangeHeader));
      } else if (method == 'HEAD' || !range) {
        length = res.contentLength >= 0 ? res.contentLength : null;
      } else {
        // 200 to a ranged GET: server ignored Range; length is the full file.
        length = res.contentLength >= 0 ? res.contentLength : null;
      }
      return ProbeResponse(
        finalUri: uri,
        statusCode: res.statusCode,
        contentType: res.headers.value(HttpHeaders.contentTypeHeader),
        contentLength: length,
        contentDisposition: res.headers.value('content-disposition'),
        acceptsRanges:
            res.headers.value(HttpHeaders.acceptRangesHeader) == 'bytes' ||
                res.statusCode == HttpStatus.partialContent,
      );
    }
    throw const ProbeFailure('The link redirects too many times.');
  }

  static String _statusReason(int code) => switch (code) {
        401 || 403 => 'The website does not allow downloading this file.',
        404 || 410 => 'The video was not found at this link.',
        405 || 501 => 'The website does not allow checking this file.',
        429 => 'The website is busy. Try again in a few minutes.',
        >= 500 => 'The website has a problem right now. Try again later.',
        _ => 'The website answered with an error ($code).',
      };
}

import 'package:flutter/foundation.dart';

/// Result of checking a pasted link before it is saved (CONT-01..03, DOWN-05).
///
/// Screens `switch` over this exhaustively. Only [UrlCheckDirectMedia] can be
/// passed to `ContentService.addFromUrl`.
@immutable
sealed class UrlCheckResult {
  const UrlCheckResult();
}

/// A downloadable video file. Show size, type and the suggested title.
class UrlCheckDirectMedia extends UrlCheckResult {
  const UrlCheckDirectMedia({
    required this.url,
    required this.mimeType,
    required this.suggestedTitle,
    required this.extension,
    this.sizeBytes,
    this.freeBytes,
  });

  /// Final URL after redirects. Pass this object to `addFromUrl`.
  final String url;
  final String mimeType;

  /// Null when the server did not send Content-Length.
  final int? sizeBytes;

  /// Free bytes on the phone at check time (null if unknown).
  final int? freeBytes;
  final String suggestedTitle;

  /// File extension without the dot, e.g. `mp4`.
  final String extension;
}

/// YouTube, Shorts, youtu.be, music/m.youtube links (CONT-03). Never saved.
class UrlCheckYouTube extends UrlCheckResult {
  const UrlCheckYouTube({required this.explanation});

  /// Parent-friendly explanation of why the app cannot save YouTube videos.
  final String explanation;

  static const String defaultExplanation =
      'YouTube videos can\'t be saved for offline viewing. YouTube\'s terms '
      'don\'t allow downloading, so this app never does it. Paste a direct '
      'link to a video file (ending in .mp4 or .webm) that you have the right '
      'to download, or import a video that is already on your phone.';
}

/// The link works but is not a video (e.g. a web page or an image).
class UrlCheckNotVideo extends UrlCheckResult {
  const UrlCheckNotVideo({this.mimeType});
  final String? mimeType;
}

/// The server could not be reached or answered with an error.
class UrlCheckUnreachable extends UrlCheckResult {
  const UrlCheckUnreachable({required this.reason, this.statusCode});

  /// Plain-language reason, e.g. "No internet connection".
  final String reason;
  final int? statusCode;
}

/// The text is not a valid http(s) link.
class UrlCheckInvalid extends UrlCheckResult {
  const UrlCheckInvalid({required this.reason});
  final String reason;
}

/// The file is bigger than the free space (with a safety margin).
class UrlCheckInsufficientStorage extends UrlCheckResult {
  const UrlCheckInsufficientStorage({
    required this.neededBytes,
    required this.freeBytes,
  });
  final int neededBytes;
  final int freeBytes;
}

/// The file is larger than the app accepts (default 4 GB).
class UrlCheckTooLarge extends UrlCheckResult {
  const UrlCheckTooLarge({required this.sizeBytes, required this.maxBytes});
  final int sizeBytes;
  final int maxBytes;
}

/// This link (or an identical file) is already in the library.
class UrlCheckDuplicate extends UrlCheckResult {
  const UrlCheckDuplicate({required this.existingVideoId, this.existingTitle});
  final String existingVideoId;
  final String? existingTitle;
}

/// Free tier is full (10 videos). Show the Premium upsell (parent area only).
class UrlCheckLimitReached extends UrlCheckResult {
  const UrlCheckLimitReached({required this.limit});
  final int limit;
}

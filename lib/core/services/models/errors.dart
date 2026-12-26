/// Typed errors thrown by the service layer.
///
/// Screens should catch [ServiceException] and map each subtype to a styled
/// error state. Every subtype carries a parent-friendly [message] that can be
/// shown as-is.
library;

sealed class ServiceException implements Exception {
  const ServiceException(this.message);

  /// Short, plain-language explanation suitable for the parent UI.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The action needs Premium. [feature] says which one.
class PremiumRequiredException extends ServiceException {
  const PremiumRequiredException(this.feature)
      : super('This needs Premium.');
  final PremiumFeature feature;
}

/// The free tier allows [limit] saved videos and it is used up.
class FreeLimitReachedException extends ServiceException {
  const FreeLimitReachedException(this.limit)
      : super('The free version keeps up to $limit videos.');
  final int limit;
}

/// Not enough free space on the phone.
class InsufficientStorageException extends ServiceException {
  const InsufficientStorageException({
    required this.neededBytes,
    required this.freeBytes,
  }) : super('Not enough free space on this phone.');
  final int neededBytes;
  final int freeBytes;
}

/// The thing (video, download, profile, category) does not exist any more.
class NotFoundException extends ServiceException {
  const NotFoundException(String what) : super('$what was not found.');
}

/// The input was rejected (bad PIN length, empty title, bad URL...).
class ValidationException extends ServiceException {
  const ValidationException(super.message);
}

/// Google Play Billing is missing or not reachable.
class BillingUnavailableException extends ServiceException {
  const BillingUnavailableException()
      : super('Google Play is not available on this phone right now.');
}

/// A file operation failed (copy on import, thumbnail write...).
class StorageOperationException extends ServiceException {
  const StorageOperationException(super.message);
}

/// Premium features, used by [PremiumRequiredException] and the feature gate.
enum PremiumFeature {
  unlimitedVideos,
  childProfiles,
  schedules,
  customCategories,
  reports,
  sessionPresets,
}

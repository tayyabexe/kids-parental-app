import 'models/parent_settings.dart';

/// Reads and writes [ParentSettings] (one row in the database).
abstract interface class SettingsService {
  /// Emits the current settings immediately, then on every change.
  Stream<ParentSettings> watch();

  Future<ParentSettings> get();

  /// Applies [update] to the current settings and saves the result.
  ///
  /// Throws `PremiumRequiredException` when the change needs Premium
  /// (enabling a schedule, more than one session preset) and the user is on
  /// the free tier. Throws `ValidationException` for out-of-range values.
  Future<ParentSettings> update(ParentSettings Function(ParentSettings) update);
}

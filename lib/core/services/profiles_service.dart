import 'models/child_profile.dart';

/// Child profiles. One default profile always exists; more are Premium.
abstract interface class ProfilesService {
  /// All profiles, default first.
  Stream<List<ChildProfile>> watchProfiles();

  /// The profile Kids Mode uses (from settings).
  Stream<ChildProfile> watchActive();

  /// Throws `PremiumRequiredException` beyond the free limit,
  /// `ValidationException` for an empty name.
  Future<ChildProfile> create({required String name, String avatarKey = 'fox'});
  Future<ChildProfile> update(String id, {String? name, String? avatarKey});

  /// Deletes a non-default profile and its history. If it was active, the
  /// default profile becomes active.
  Future<void> delete(String id);
  Future<void> setActive(String id);
}

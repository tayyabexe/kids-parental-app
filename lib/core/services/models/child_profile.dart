import 'package:flutter/foundation.dart';

/// A child profile (more than one is Premium).
@immutable
class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.avatarKey,
    required this.createdAt,
    this.isDefault = false,
  });

  final String id;
  final String name;

  /// Key of a bundled avatar/emoji the UI draws (e.g. `fox`, `bear`).
  final String avatarKey;
  final DateTime createdAt;

  /// The built-in profile; it always exists and cannot be deleted.
  final bool isDefault;

  @override
  bool operator ==(Object other) =>
      other is ChildProfile &&
      other.id == id &&
      other.name == name &&
      other.avatarKey == avatarKey &&
      other.isDefault == isDefault;
  @override
  int get hashCode => Object.hash(id, name, avatarKey, isDefault);
}

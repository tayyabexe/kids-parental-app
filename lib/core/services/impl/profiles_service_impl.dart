import 'dart:async';

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../models/billing.dart';
import '../models/child_profile.dart';
import '../models/errors.dart';
import '../models/parent_settings.dart';
import '../profiles_service.dart';
import '../settings_service.dart';
import 'premium_check.dart';
import 'stream_utils.dart';

ChildProfile _fromRow(ChildProfileRow r) => ChildProfile(
      id: r.id,
      name: r.name,
      avatarKey: r.avatarKey,
      createdAt: r.createdAt,
      isDefault: r.isDefault,
    );

/// Real [ProfilesService]: child profiles in Drift, active profile in
/// settings. More than one profile is Premium.
class ProfilesServiceImpl implements ProfilesService {
  ProfilesServiceImpl(this._db, this._settings, this._isPremium);

  final AppDatabase _db;
  final SettingsService _settings;
  final PremiumCheck _isPremium;

  Future<void> _ensureDefault() => _db.into(_db.childProfiles).insert(
      ChildProfilesCompanion.insert(
          id: ParentSettings.defaultProfileId,
          name: 'My child',
          isDefault: const Value(true)),
      mode: InsertMode.insertOrIgnore);

  SimpleSelectStatement<$ChildProfilesTable, ChildProfileRow> _all() =>
      _db.select(_db.childProfiles)
        ..orderBy([
          (p) => OrderingTerm.desc(p.isDefault),
          (p) => OrderingTerm.asc(p.createdAt),
        ]);

  @override
  Stream<List<ChildProfile>> watchProfiles() async* {
    await _ensureDefault();
    yield* _all().watch().map((l) => l.map(_fromRow).toList());
  }

  @override
  Stream<ChildProfile> watchActive() => _settings
      .watch()
      .map((s) => s.activeProfileId)
      .distinct()
      .switchMap((id) => watchProfiles().map((list) => list.firstWhere(
          (p) => p.id == id,
          orElse: () => list.firstWhere((p) => p.isDefault,
              orElse: () => list.first))));

  String _validName(String name) {
    final n = name.trim();
    if (n.isEmpty) throw const ValidationException('Add a name.');
    if (n.length > 20) {
      throw const ValidationException('Keep the name under 20 letters.');
    }
    return n;
  }

  @override
  Future<ChildProfile> create(
      {required String name, String avatarKey = 'fox'}) async {
    final premium = _isPremium();
    await _ensureDefault();
    final n = _validName(name);
    final count = (await _all().get()).length;
    final max = premium
        ? FreeTierLimits.premiumMaxChildProfiles
        : FreeTierLimits.maxChildProfiles;
    if (count >= max) {
      if (!premium) {
        throw const PremiumRequiredException(PremiumFeature.childProfiles);
      }
      throw ValidationException('You can have up to $max profiles.');
    }
    final id = 'p${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
    await _db.into(_db.childProfiles).insert(ChildProfilesCompanion.insert(
        id: id, name: n, avatarKey: Value(avatarKey)));
    return _fromRow(await (_db.select(_db.childProfiles)
          ..where((p) => p.id.equals(id)))
        .getSingle());
  }

  @override
  Future<ChildProfile> update(String id, {String? name, String? avatarKey}) async {
    await _ensureDefault();
    final row = await (_db.select(_db.childProfiles)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
    if (row == null) throw const NotFoundException('Profile');
    await (_db.update(_db.childProfiles)..where((p) => p.id.equals(id))).write(
      ChildProfilesCompanion(
        name: name == null ? const Value.absent() : Value(_validName(name)),
        avatarKey: Value.absentIfNull(avatarKey),
      ),
    );
    return _fromRow(await (_db.select(_db.childProfiles)
          ..where((p) => p.id.equals(id)))
        .getSingle());
  }

  @override
  Future<void> delete(String id) async {
    final row = await (_db.select(_db.childProfiles)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
    if (row == null || row.isDefault) return;
    await _db.transaction(() async {
      await (_db.delete(_db.playbackHistory)..where((h) => h.profileId.equals(id)))
          .go();
      await (_db.delete(_db.watchEvents)..where((e) => e.profileId.equals(id))).go();
      await (_db.delete(_db.childProfiles)..where((p) => p.id.equals(id))).go();
    });
    if ((await _settings.get()).activeProfileId == id) {
      await _settings.update(
          (s) => s.copyWith(activeProfileId: ParentSettings.defaultProfileId));
    }
  }

  @override
  Future<void> setActive(String id) async {
    final premium = _isPremium();
    await _ensureDefault();
    final row = await (_db.select(_db.childProfiles)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
    if (row == null) throw const NotFoundException('Profile');
    if (!row.isDefault && !premium) {
      throw const PremiumRequiredException(PremiumFeature.childProfiles);
    }
    await _settings.update((s) => s.copyWith(activeProfileId: id));
  }
}

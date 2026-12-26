import 'dart:convert';

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../models/billing.dart';
import '../models/errors.dart';
import '../models/parent_settings.dart';
import '../settings_service.dart';
import 'premium_check.dart';

/// [SettingsService] backed by the single `parent_settings_table` row.
class SettingsServiceImpl implements SettingsService {
  SettingsServiceImpl(this._db, this._isPremium);

  final AppDatabase _db;
  final PremiumCheck _isPremium;

  Future<void> _ensureRow() => _db.into(_db.parentSettingsTable).insert(
      ParentSettingsTableCompanion.insert(id: const Value(1)),
      mode: InsertMode.insertOrIgnore);

  static ParentSettings fromRow(ParentSettingsTableData r) {
    List<int> presets;
    try {
      presets = (jsonDecode(r.sessionPresetsJson) as List)
          .map((e) => (e as num).toInt())
          .toList();
    } catch (_) {
      presets = const [30];
    }
    KidsSchedule schedule;
    try {
      final m = jsonDecode(r.scheduleJson);
      schedule = m is Map<String, Object?> && m.isNotEmpty
          ? KidsSchedule.fromJson(m)
          : const KidsSchedule();
    } catch (_) {
      schedule = const KidsSchedule();
    }
    return ParentSettings(
      defaultSessionMinutes: r.sessionDurationMinutes,
      maxVolumePercent: r.maxVolumePercent,
      autoplayNext: r.autoplayNext,
      kioskLevel: r.level2KioskEnabled ? KioskLevel.lockTask : KioskLevel.standard,
      sessionPresetsMinutes: presets.isEmpty ? const [30] : presets,
      schedule: schedule,
      activeProfileId: r.activeProfileId,
      keepScreenOn: r.keepScreenOn,
    );
  }

  /// Applies free-tier rules when reading, so lapsed Premium features stop
  /// working without deleting the parent's choices.
  ParentSettings _effective(ParentSettings s) {
    if (_isPremium()) return s;
    return s.copyWith(
      schedule: s.schedule.copyWith(enabled: false),
      sessionPresetsMinutes:
          s.sessionPresetsMinutes.take(FreeTierLimits.maxSessionPresets).toList(),
    );
  }

  @override
  Stream<ParentSettings> watch() async* {
    await _ensureRow();
    yield* (_db.select(_db.parentSettingsTable)..where((t) => t.id.equals(1)))
        .watchSingle()
        .map((r) => _effective(fromRow(r)));
  }

  @override
  Future<ParentSettings> get() async {
    await _ensureRow();
    final r = await (_db.select(_db.parentSettingsTable)
          ..where((t) => t.id.equals(1)))
        .getSingle();
    return _effective(fromRow(r));
  }

  @override
  Future<ParentSettings> update(
      ParentSettings Function(ParentSettings) update) async {
    final current = await get();
    final next = update(current);
    _validate(current, next);
    await _db.update(_db.parentSettingsTable).replace(
          ParentSettingsTableCompanion(
            id: const Value(1),
            sessionDurationMinutes: Value(next.defaultSessionMinutes),
            maxVolumePercent: Value(next.maxVolumePercent),
            level2KioskEnabled: Value(next.kioskLevel == KioskLevel.lockTask),
            autoplayNext: Value(next.autoplayNext),
            sessionPresetsJson: Value(jsonEncode(next.sessionPresetsMinutes)),
            scheduleJson: Value(jsonEncode(next.schedule.toJson())),
            activeProfileId: Value(next.activeProfileId),
            keepScreenOn: Value(next.keepScreenOn),
            updatedAt: Value(DateTime.now()),
          ),
        );
    return get();
  }

  void _validate(ParentSettings current, ParentSettings next) {
    if (next.maxVolumePercent < 0 || next.maxVolumePercent > 100) {
      throw const ValidationException('Volume must be between 0% and 100%.');
    }
    if (next.defaultSessionMinutes < 1 || next.defaultSessionMinutes > 720) {
      throw const ValidationException(
          'Session length must be between 1 minute and 12 hours.');
    }
    if (next.sessionPresetsMinutes.any((m) => m < 1 || m > 720)) {
      throw const ValidationException(
          'Each preset must be between 1 minute and 12 hours.');
    }
    final s = next.schedule;
    if (s.startMinute < 0 ||
        s.startMinute > 1439 ||
        s.endMinute < 1 ||
        s.endMinute > 1440 ||
        s.startMinute == s.endMinute) {
      throw const ValidationException('Pick a valid start time and bedtime.');
    }
    if (s.enabled && s.days.isEmpty) {
      throw const ValidationException('Pick at least one day.');
    }
    if (_isPremium()) {
      if (next.sessionPresetsMinutes.length >
          FreeTierLimits.premiumMaxSessionPresets) {
        throw const ValidationException('You can save up to 6 presets.');
      }
      return;
    }
    if (next.schedule.enabled) {
      throw const PremiumRequiredException(PremiumFeature.schedules);
    }
    if (next.sessionPresetsMinutes.length > FreeTierLimits.maxSessionPresets) {
      throw const PremiumRequiredException(PremiumFeature.sessionPresets);
    }
  }
}

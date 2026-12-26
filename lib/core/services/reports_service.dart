import 'models/reports.dart';

/// Watch-history reports for the parent dashboard (Premium).
abstract interface class ReportsService {
  /// Report for the last [days] days including today. [profileId] null =
  /// all profiles. Re-emits when new watch time is recorded.
  Stream<WatchReport> watchReport({int days = 7, String? profileId});

  /// Today's total watch time (shown free on the dashboard).
  Stream<Duration> watchTodayTotal({String? profileId});
}

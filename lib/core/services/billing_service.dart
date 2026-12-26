import 'models/billing.dart';

/// Google Play Billing (premium_monthly, premium_yearly, premium_lifetime).
///
/// Only ever called from screens inside the PIN-protected parent area. The
/// service never starts a purchase on its own.
abstract interface class BillingService {
  /// Emits the current state immediately, then on every change.
  Stream<BillingState> watch();

  BillingState get current;

  /// Connects to Play, loads products, replays pending purchases. Called at
  /// startup; safe to call again ("Try again" button).
  Future<void> initialize();

  /// Opens the Play purchase sheet for [productId]. The outcome arrives on
  /// [watch] (flow -> purchased / canceled / error). Throws
  /// `BillingUnavailableException` when Play is missing.
  Future<void> buy(String productId);

  /// Asks Play for past purchases ("Restore purchases").
  Future<void> restore();
}

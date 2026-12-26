import 'package:flutter/foundation.dart';

/// Play Console product ids. Create exactly these in the Play Console.
abstract final class ProductIds {
  /// Auto-renewing subscription, 1 month.
  static const String monthly = 'premium_monthly';

  /// Auto-renewing subscription, 1 year.
  static const String yearly = 'premium_yearly';

  /// One-time (non-consumable) in-app product.
  static const String lifetime = 'premium_lifetime';

  static const Set<String> all = {monthly, yearly, lifetime};
  static const Set<String> subscriptions = {monthly, yearly};
}

enum ProductPeriod { monthly, yearly, lifetime }

/// A product as Play returns it, with a localised price.
@immutable
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.period,
    this.rawPrice,
    this.currencyCode,
  });

  final String id;
  final String title;
  final String description;

  /// Localised, ready to show, e.g. "Rs 450.00".
  final String price;
  final ProductPeriod period;
  final double? rawPrice;
  final String? currencyCode;
}

/// Offline-cached Premium entitlement.
@immutable
class Entitlement {
  const Entitlement({
    required this.isPremium,
    this.productId,
    this.purchasedAt,
    this.lastVerifiedAt,
    this.expiresAt,
  });

  static const Entitlement free = Entitlement(isPremium: false);

  final bool isPremium;
  final String? productId;
  final DateTime? purchasedAt;

  /// Last time Play confirmed the purchase (restore / purchase stream).
  final DateTime? lastVerifiedAt;

  /// When the cached entitlement stops counting unless Play confirms it
  /// again. Null for lifetime.
  final DateTime? expiresAt;

  bool get isLifetime => productId == ProductIds.lifetime;

  @override
  bool operator ==(Object other) =>
      other is Entitlement &&
      other.isPremium == isPremium &&
      other.productId == productId &&
      other.expiresAt == expiresAt &&
      other.lastVerifiedAt == lastVerifiedAt;
  @override
  int get hashCode =>
      Object.hash(isPremium, productId, expiresAt, lastVerifiedAt);
}

/// Where a purchase flow stands. Show a spinner for [pending]/[purchasing].
enum PurchaseFlowStatus { idle, purchasing, pending, purchased, error, canceled }

/// Everything the paywall needs. Watch `billingStateProvider`.
@immutable
class BillingState {
  const BillingState({
    this.storeAvailable = false,
    this.loading = true,
    this.products = const [],
    this.entitlement = Entitlement.free,
    this.flow = PurchaseFlowStatus.idle,
    this.activeProductId,
    this.errorMessage,
  });

  /// False when Play Store / Billing is missing: show a calm message and keep
  /// the app fully usable on the free tier.
  final bool storeAvailable;
  final bool loading;

  /// Sorted monthly, yearly, lifetime. May be empty if Play has no products.
  final List<StoreProduct> products;
  final Entitlement entitlement;
  final PurchaseFlowStatus flow;
  final String? activeProductId;
  final String? errorMessage;

  bool get isPremium => entitlement.isPremium;

  BillingState copyWith({
    bool? storeAvailable,
    bool? loading,
    List<StoreProduct>? products,
    Entitlement? entitlement,
    PurchaseFlowStatus? flow,
    String? activeProductId,
    String? errorMessage,
    bool clearError = false,
    bool clearActive = false,
  }) =>
      BillingState(
        storeAvailable: storeAvailable ?? this.storeAvailable,
        loading: loading ?? this.loading,
        products: products ?? this.products,
        entitlement: entitlement ?? this.entitlement,
        flow: flow ?? this.flow,
        activeProductId:
            clearActive ? null : (activeProductId ?? this.activeProductId),
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
}

/// Free tier limits (single source of truth).
abstract final class FreeTierLimits {
  static const int maxVideos = 10;
  static const int maxSessionPresets = 1;
  static const int maxChildProfiles = 1;
  static const bool customCategories = false;
  static const bool reports = false;
  static const bool schedules = false;

  /// Premium caps (sanity limits, not upsells).
  static const int premiumMaxSessionPresets = 6;
  static const int premiumMaxChildProfiles = 6;
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../models/billing.dart';

enum StorePurchaseStatus { pending, purchased, restored, error, canceled }

/// A purchase update, independent of the plugin.
@immutable
class StorePurchase {
  const StorePurchase({
    required this.productId,
    required this.status,
    this.purchaseId,
    this.transactionDate,
    this.errorMessage,
    this.needsCompletion = false,
    this.raw,
  });
  final String productId;
  final StorePurchaseStatus status;
  final String? purchaseId;
  final DateTime? transactionDate;
  final String? errorMessage;

  /// Must be acknowledged (completePurchase) or Play refunds it in 3 days.
  final bool needsCompletion;
  final Object? raw;
}

/// Google Play Billing, wrapped so the service logic is unit-testable.
abstract interface class StoreGateway {
  Future<bool> isAvailable();
  Future<List<StoreProduct>> queryProducts(Set<String> ids);
  Stream<List<StorePurchase>> get purchaseUpdates;

  /// Opens the Play purchase sheet. False if it could not be shown.
  Future<bool> buy(String productId);
  Future<void> restore();
  Future<void> complete(StorePurchase purchase);

  /// Products the Play account owns right now (active subscriptions and
  /// one-time purchases), or null when Play could not answer.
  Future<List<StorePurchase>?> queryOwned();
}

/// [StoreGateway] over `in_app_purchase`.
class InAppPurchaseGateway implements StoreGateway {
  InAppPurchaseGateway([InAppPurchase? iap])
      : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;
  final Map<String, ProductDetails> _details = {};

  @override
  Future<bool> isAvailable() async {
    try {
      return await _iap.isAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<StoreProduct>> queryProducts(Set<String> ids) async {
    final res = await _iap.queryProductDetails(ids);
    final out = <StoreProduct>[];
    for (final d in res.productDetails) {
      // Subscriptions can come back once per offer; keep the first (base plan).
      if (_details.containsKey(d.id) && out.any((p) => p.id == d.id)) continue;
      _details[d.id] = d;
      out.add(StoreProduct(
        id: d.id,
        title: _cleanTitle(d.title),
        description: d.description,
        price: d.price,
        period: switch (d.id) {
          ProductIds.monthly => ProductPeriod.monthly,
          ProductIds.yearly => ProductPeriod.yearly,
          _ => ProductPeriod.lifetime,
        },
        rawPrice: d.rawPrice,
        currencyCode: d.currencyCode,
      ));
    }
    return out;
  }

  /// Play appends " (App name)" to titles.
  static String _cleanTitle(String t) =>
      t.replaceAll(RegExp(r'\s*\([^)]*\)\s*$'), '');

  static StorePurchase _map(PurchaseDetails p) => StorePurchase(
        productId: p.productID,
        status: switch (p.status) {
          PurchaseStatus.pending => StorePurchaseStatus.pending,
          PurchaseStatus.purchased => StorePurchaseStatus.purchased,
          PurchaseStatus.restored => StorePurchaseStatus.restored,
          PurchaseStatus.error => StorePurchaseStatus.error,
          PurchaseStatus.canceled => StorePurchaseStatus.canceled,
        },
        purchaseId: p.purchaseID,
        transactionDate: p.transactionDate == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                int.tryParse(p.transactionDate!) ?? 0),
        errorMessage: p.error?.message,
        needsCompletion: p.pendingCompletePurchase,
        raw: p,
      );

  @override
  Stream<List<StorePurchase>> get purchaseUpdates =>
      _iap.purchaseStream.map((l) => l.map(_map).toList());

  @override
  Future<bool> buy(String productId) async {
    var d = _details[productId];
    if (d == null) {
      await queryProducts(ProductIds.all);
      d = _details[productId];
      if (d == null) return false;
    }
    // Subscriptions and the lifetime product are both non-consumable.
    return _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: d));
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  @override
  Future<void> complete(StorePurchase purchase) async {
    final raw = purchase.raw;
    if (raw is PurchaseDetails && raw.pendingCompletePurchase) {
      await _iap.completePurchase(raw);
    }
  }

  @override
  Future<List<StorePurchase>?> queryOwned() async {
    try {
      final addition =
          _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
      final res = await addition.queryPastPurchases();
      if (res.error != null) return null;
      return res.pastPurchases.map(_map).toList();
    } catch (_) {
      return null;
    }
  }
}

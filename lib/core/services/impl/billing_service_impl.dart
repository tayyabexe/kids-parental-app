import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../billing_service.dart';
import '../models/billing.dart';
import '../models/errors.dart';
import 'store_gateway.dart';

/// Offline entitlement rules (pure, unit-tested).
///
/// There is no server: purchases are trusted as Google Play reports them on
/// the device. A cached subscription keeps working offline for one billing
/// period plus a short grace after the last time Play confirmed it.
abstract final class EntitlementPolicy {
  static const Duration grace = Duration(days: 3);

  static Duration validityFor(String productId) => switch (productId) {
        ProductIds.monthly => const Duration(days: 31),
        ProductIds.yearly => const Duration(days: 366),
        _ => Duration.zero,
      };

  static int _rank(String id) => switch (id) {
        ProductIds.lifetime => 3,
        ProductIds.yearly => 2,
        ProductIds.monthly => 1,
        _ => 0,
      };

  static Entitlement grant(String productId, DateTime now,
          {DateTime? purchasedAt}) =>
      Entitlement(
        isPremium: true,
        productId: productId,
        purchasedAt: purchasedAt ?? now,
        lastVerifiedAt: now,
        expiresAt: productId == ProductIds.lifetime
            ? null
            : now.add(validityFor(productId) + grace),
      );

  /// What the cached value means right now.
  static Entitlement effective(Entitlement cached, DateTime now) {
    if (!cached.isPremium) return Entitlement.free;
    final exp = cached.expiresAt;
    if (exp != null && now.isAfter(exp)) return Entitlement.free;
    return cached;
  }

  /// Applies a definitive list of owned products from Play.
  static Entitlement reconcile(
      Entitlement cached, List<StorePurchase> owned, DateTime now) {
    final valid = owned
        .where((p) =>
            ProductIds.all.contains(p.productId) &&
            (p.status == StorePurchaseStatus.purchased ||
                p.status == StorePurchaseStatus.restored))
        .toList()
      ..sort((a, b) => _rank(b.productId).compareTo(_rank(a.productId)));
    if (valid.isEmpty) return Entitlement.free;
    final best = valid.first;
    return grant(best.productId, now,
        purchasedAt: cached.productId == best.productId
            ? cached.purchasedAt
            : best.transactionDate);
  }

  /// Keeps the better of the current and a newly purchased entitlement.
  static Entitlement upgrade(Entitlement current, Entitlement incoming) {
    if (!current.isPremium) return incoming;
    if (_rank(incoming.productId ?? '') >= _rank(current.productId ?? '')) {
      return incoming;
    }
    return current;
  }

  static Map<String, Object?> toJson(Entitlement e) => {
        'premium': e.isPremium,
        'product': e.productId,
        'purchased': e.purchasedAt?.millisecondsSinceEpoch,
        'verified': e.lastVerifiedAt?.millisecondsSinceEpoch,
        'expires': e.expiresAt?.millisecondsSinceEpoch,
      };

  static Entitlement fromJson(Object? raw) {
    if (raw is! Map) return Entitlement.free;
    DateTime? d(Object? v) =>
        v is num ? DateTime.fromMillisecondsSinceEpoch(v.toInt()) : null;
    return Entitlement(
      isPremium: raw['premium'] == true,
      productId: raw['product'] as String?,
      purchasedAt: d(raw['purchased']),
      lastVerifiedAt: d(raw['verified']),
      expiresAt: d(raw['expires']),
    );
  }
}

/// Real [BillingService] over Google Play Billing with an offline cache in
/// Keystore-backed secure storage.
class BillingServiceImpl implements BillingService {
  BillingServiceImpl({
    required this._gateway,
    required this._storage,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now {
    _sub = _gateway.purchaseUpdates.listen(
      (list) {
        _queue = _queue.then((_) => _onPurchases(list));
      },
      onError: (Object e) => debugPrint('Purchase stream error: $e'),
    );
    _cacheLoaded = _loadCache();
  }

  static const String storageKey = 'premium_entitlement_v1';

  final StoreGateway _gateway;
  final FlutterSecureStorage _storage;
  final DateTime Function() _now;
  late final StreamSubscription<List<StorePurchase>> _sub;
  late final Future<void> _cacheLoaded;
  Future<void> _queue = Future.value();
  Entitlement _cached = Entitlement.free;

  BillingState _state = const BillingState();
  final StreamController<BillingState> _controller =
      StreamController<BillingState>.broadcast();

  /// Completes when queued purchase updates are processed (tests).
  Future<void> get settled async {
    Future<void> q;
    do {
      q = _queue;
      await Future<void>.delayed(Duration.zero);
      await q;
    } while (!identical(q, _queue));
  }

  @override
  BillingState get current => _state;

  @override
  Stream<BillingState> watch() async* {
    await _cacheLoaded;
    yield _state;
    yield* _controller.stream;
  }

  void _emit(BillingState s) {
    _state = s;
    if (!_controller.isClosed) _controller.add(s);
  }

  Future<void> _loadCache() async {
    try {
      final raw = await _storage.read(key: storageKey);
      _cached =
          raw == null ? Entitlement.free : EntitlementPolicy.fromJson(jsonDecode(raw));
    } catch (_) {
      _cached = Entitlement.free;
    }
    _emit(_state.copyWith(
        entitlement: EntitlementPolicy.effective(_cached, _now())));
  }

  Future<void> _save(Entitlement e) async {
    _cached = e;
    await _storage.write(
        key: storageKey, value: jsonEncode(EntitlementPolicy.toJson(e)));
  }

  @override
  Future<void> initialize() async {
    await _cacheLoaded;
    _emit(_state.copyWith(loading: true, clearError: true));
    final available = await _gateway.isAvailable();
    if (!available) {
      _emit(_state.copyWith(
        loading: false,
        storeAvailable: false,
        entitlement: EntitlementPolicy.effective(_cached, _now()),
      ));
      return;
    }
    List<StoreProduct> products = const [];
    try {
      products = [...await _gateway.queryProducts(ProductIds.all)]
        ..sort((a, b) => a.period.index.compareTo(b.period.index));
    } catch (e) {
      debugPrint('queryProducts failed: $e');
    }
    final owned = await _gateway.queryOwned();
    if (owned != null) {
      final next = EntitlementPolicy.reconcile(_cached, owned, _now());
      await _save(next);
      for (final p in owned.where((p) => p.needsCompletion)) {
        await _safeComplete(p);
      }
    }
    _emit(_state.copyWith(
      loading: false,
      storeAvailable: true,
      products: products,
      entitlement: EntitlementPolicy.effective(_cached, _now()),
    ));
  }

  @override
  Future<void> buy(String productId) async {
    if (!ProductIds.all.contains(productId)) {
      throw const ValidationException('Unknown product.');
    }
    if (!await _gateway.isAvailable()) {
      _emit(_state.copyWith(storeAvailable: false));
      throw const BillingUnavailableException();
    }
    _emit(_state.copyWith(
        flow: PurchaseFlowStatus.purchasing,
        activeProductId: productId,
        clearError: true));
    final shown = await _gateway.buy(productId);
    if (!shown) {
      _emit(_state.copyWith(
          flow: PurchaseFlowStatus.error,
          errorMessage: 'Google Play could not open the purchase. Try again.',
          clearActive: true));
    }
  }

  @override
  Future<void> restore() async {
    if (!await _gateway.isAvailable()) {
      _emit(_state.copyWith(storeAvailable: false));
      throw const BillingUnavailableException();
    }
    await _gateway.restore();
    final owned = await _gateway.queryOwned();
    if (owned != null) {
      await _save(EntitlementPolicy.reconcile(_cached, owned, _now()));
    }
    _emit(_state.copyWith(
        flow: PurchaseFlowStatus.idle,
        entitlement: EntitlementPolicy.effective(_cached, _now())));
  }

  Future<void> _safeComplete(StorePurchase p) async {
    try {
      await _gateway.complete(p);
    } catch (e) {
      debugPrint('completePurchase failed: $e');
    }
  }

  Future<void> _onPurchases(List<StorePurchase> list) async {
    await _cacheLoaded;
    for (final p in list) {
      final mine = ProductIds.all.contains(p.productId);
      switch (p.status) {
        case StorePurchaseStatus.pending:
          if (mine) {
            _emit(_state.copyWith(
                flow: PurchaseFlowStatus.pending, activeProductId: p.productId));
          }
        case StorePurchaseStatus.purchased:
        case StorePurchaseStatus.restored:
          if (mine) {
            final next = EntitlementPolicy.upgrade(
                EntitlementPolicy.effective(_cached, _now()),
                EntitlementPolicy.grant(p.productId, _now(),
                    purchasedAt: p.transactionDate));
            await _save(next);
            _emit(_state.copyWith(
              flow: p.status == StorePurchaseStatus.purchased
                  ? PurchaseFlowStatus.purchased
                  : _state.flow,
              entitlement: EntitlementPolicy.effective(_cached, _now()),
              clearActive: true,
              clearError: true,
            ));
          }
        case StorePurchaseStatus.error:
          if (mine) {
            _emit(_state.copyWith(
                flow: PurchaseFlowStatus.error,
                errorMessage: 'The purchase did not go through. No money was taken.',
                clearActive: true));
          }
        case StorePurchaseStatus.canceled:
          if (mine) {
            _emit(_state.copyWith(
                flow: PurchaseFlowStatus.canceled, clearActive: true));
          }
      }
      if (p.needsCompletion) await _safeComplete(p);
    }
  }

  Future<void> dispose() async {
    await _sub.cancel();
    await _controller.close();
  }
}

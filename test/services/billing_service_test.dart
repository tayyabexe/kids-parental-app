import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/services/fakes/in_memory_secure_storage.dart';
import 'package:kids_cartoon_hub/core/services/impl/billing_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/impl/store_gateway.dart';
import 'package:kids_cartoon_hub/core/services/models/billing.dart';
import 'package:kids_cartoon_hub/core/services/models/errors.dart';

class FakeGateway implements StoreGateway {
  bool available = true;
  bool buyShown = true;
  List<StorePurchase>? owned = [];
  final List<String> bought = [];
  final List<StorePurchase> completed = [];
  int restores = 0;
  final StreamController<List<StorePurchase>> c = StreamController.broadcast();

  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<List<StoreProduct>> queryProducts(Set<String> ids) async => const [
        StoreProduct(id: ProductIds.lifetime, title: 'Forever', description: '', price: r'$40', period: ProductPeriod.lifetime),
        StoreProduct(id: ProductIds.monthly, title: 'Monthly', description: '', price: r'$3', period: ProductPeriod.monthly),
        StoreProduct(id: ProductIds.yearly, title: 'Yearly', description: '', price: r'$20', period: ProductPeriod.yearly),
      ];
  @override
  Stream<List<StorePurchase>> get purchaseUpdates => c.stream;
  @override
  Future<bool> buy(String productId) async {
    bought.add(productId);
    return buyShown;
  }

  @override
  Future<void> restore() async => restores++;
  @override
  Future<void> complete(StorePurchase purchase) async => completed.add(purchase);
  @override
  Future<List<StorePurchase>?> queryOwned() async => owned;
}

void main() {
  late FakeGateway gw;
  late InMemorySecureStorage storage;
  late DateTime now;

  BillingServiceImpl make() =>
      BillingServiceImpl(gateway: gw, storage: storage, clock: () => now);

  setUp(() {
    gw = FakeGateway();
    storage = InMemorySecureStorage();
    now = DateTime(2026, 12, 26);
  });

  test('initialize loads sorted products; free by default', () async {
    final b = make();
    await b.initialize();
    expect(b.current.storeAvailable, isTrue);
    expect(b.current.products.map((p) => p.id),
        [ProductIds.monthly, ProductIds.yearly, ProductIds.lifetime]);
    expect(b.current.isPremium, isFalse);
  });

  test('purchase flow grants premium, completes, and caches', () async {
    final b = make();
    await b.initialize();
    await b.buy(ProductIds.yearly);
    expect(b.current.flow, PurchaseFlowStatus.purchasing);
    gw.c.add([const StorePurchase(
        productId: ProductIds.yearly, status: StorePurchaseStatus.pending)]);
    await b.settled;
    expect(b.current.flow, PurchaseFlowStatus.pending);
    expect(b.current.isPremium, isFalse);
    gw.c.add([const StorePurchase(
        productId: ProductIds.yearly,
        status: StorePurchaseStatus.purchased,
        needsCompletion: true)]);
    await b.settled;
    expect(b.current.isPremium, isTrue);
    expect(b.current.flow, PurchaseFlowStatus.purchased);
    expect(gw.completed, hasLength(1));
    final cached = jsonDecode(storage.store[BillingServiceImpl.storageKey]!);
    expect(cached['product'], ProductIds.yearly);
    await b.dispose();

    // Offline restart: cache still grants premium.
    gw.available = false;
    final b2 = make();
    await b2.initialize();
    expect(b2.current.storeAvailable, isFalse);
    expect(b2.current.isPremium, isTrue);
    // ...but not after the cached period + grace.
    now = now.add(const Duration(days: 370));
    final b3 = make();
    await b3.initialize();
    expect(b3.current.isPremium, isFalse);
  });

  test('error and cancel leave free tier with a calm message', () async {
    final b = make();
    await b.initialize();
    await b.buy(ProductIds.monthly);
    gw.c.add([const StorePurchase(
        productId: ProductIds.monthly, status: StorePurchaseStatus.error, errorMessage: 'x')]);
    await b.settled;
    expect(b.current.flow, PurchaseFlowStatus.error);
    expect(b.current.errorMessage, contains('No money'));
    gw.c.add([const StorePurchase(
        productId: ProductIds.monthly, status: StorePurchaseStatus.canceled)]);
    await b.settled;
    expect(b.current.flow, PurchaseFlowStatus.canceled);
    expect(b.current.isPremium, isFalse);
  });

  test('store unavailable: buy and restore throw, app stays usable', () async {
    gw.available = false;
    final b = make();
    await b.initialize();
    expect(b.current.storeAvailable, isFalse);
    expect(b.current.loading, isFalse);
    await expectLater(b.buy(ProductIds.lifetime), throwsA(isA<BillingUnavailableException>()));
    await expectLater(b.restore(), throwsA(isA<BillingUnavailableException>()));
    await expectLater(b.buy('nope'), throwsA(isA<ValidationException>()));
  });

  test('Play owned list is definitive: restore and revoke', () async {
    gw.owned = [const StorePurchase(
        productId: ProductIds.lifetime, status: StorePurchaseStatus.purchased)];
    final b = make();
    await b.initialize();
    expect(b.current.isPremium, isTrue);
    expect(b.current.entitlement.isLifetime, isTrue);
    gw.owned = [];
    await b.restore();
    expect(gw.restores, 1);
    expect(b.current.isPremium, isFalse);
  });

  test('Play unreachable (owned == null) keeps the cache', () async {
    storage.store[BillingServiceImpl.storageKey] = jsonEncode(EntitlementPolicy.toJson(
        EntitlementPolicy.grant(ProductIds.monthly, now)));
    gw.owned = null;
    final b = make();
    await b.initialize();
    expect(b.current.isPremium, isTrue);
  });

  test('policy: ranking and expiry', () {
    final m = EntitlementPolicy.grant(ProductIds.monthly, now);
    expect(m.expiresAt, now.add(const Duration(days: 34)));
    final l = EntitlementPolicy.grant(ProductIds.lifetime, now);
    expect(l.expiresAt, isNull);
    expect(EntitlementPolicy.upgrade(l, m), l);
    expect(EntitlementPolicy.upgrade(m, l), l);
    expect(EntitlementPolicy.effective(m, now.add(const Duration(days: 35))).isPremium, isFalse);
    final r = EntitlementPolicy.reconcile(Entitlement.free, const [
      StorePurchase(productId: ProductIds.monthly, status: StorePurchaseStatus.purchased),
      StorePurchase(productId: ProductIds.yearly, status: StorePurchaseStatus.purchased),
      StorePurchase(productId: 'other_app_item', status: StorePurchaseStatus.purchased),
    ], now);
    expect(r.productId, ProductIds.yearly);
    expect(EntitlementPolicy.fromJson(EntitlementPolicy.toJson(r)), r);
  });
}

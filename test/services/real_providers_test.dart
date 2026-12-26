import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/database/app_database.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_native_bridge.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_overrides.dart';
import 'package:kids_cartoon_hub/core/services/fakes/in_memory_secure_storage.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/storage/storage_service.dart';

import 'billing_service_test.dart' show FakeGateway;
import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('production providers wire together (with device seams faked)',
      () async {
    final tmp = await Directory.systemTemp.createTemp('kch_prov_');
    final db = AppDatabase(NativeDatabase.memory());
    final bridge = FakeNativeBridge();
    final storage = InMemorySecureStorage();
    final gw = FakeGateway();
    final c = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      nativeBridgeProvider.overrideWithValue(bridge),
      secureStorageProvider.overrideWithValue(storage),
      storageServiceProvider.overrideWithValue(StorageService(tmp)),
      downloadEngineProvider.overrideWithValue(FakeEngine()),
      storeGatewayProvider.overrideWithValue(gw),
      parentSecurityServiceProvider.overrideWithValue(
          ParentSecurityService(storage, const WallSecurityClock(), fastTestHasher)),
    ]);
    addTearDown(() async {
      c.dispose();
      await db.close();
      await tmp.delete(recursive: true);
    });

    await c.read(appBootstrapProvider.future);
    expect(c.read(billingServiceProvider).current.storeAvailable, isTrue);
    expect(await c.read(parentSettingsProvider.future), isA<ParentSettings>());
    expect((await c.read(categoriesProvider.future)), hasLength(5));
    expect((await c.read(kidsCatalogProvider.future)).isEmpty, isTrue);
    expect((await c.read(profilesProvider.future)).single.isDefault, isTrue);
    expect((await c.read(contentServiceProvider).quota()).limit, FreeTierLimits.maxVideos);
    c.listen(videoQuotaProvider, (_, _) {});
    expect((await c.read(videoQuotaProvider.future)).limit, FreeTierLimits.maxVideos);

    c.listen(sessionStateProvider, (_, _) {});
    await c.read(sessionServiceProvider).start(const SessionConfig(
        duration: Duration(minutes: 15), maxVolumePercent: 35));
    expect(c.read(sessionServiceProvider).current, isA<SessionActive>());
    expect(bridge.ceiling, 35);
    await c.read(kioskServiceProvider).setChildVolume(1.0);
    expect(bridge.volume, closeTo(0.35, 0.001));
    expect(await c.read(kioskServiceProvider).childVolume(), closeTo(1.0, 0.001));
    await c.read(sessionServiceProvider).end();
    expect(bridge.ceiling, isNull);
  });
}

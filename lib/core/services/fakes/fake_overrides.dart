import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/auth/data/parent_security_service.dart';
import '../../../features/auth/presentation/auth_notifier.dart';
import '../providers.dart';
import 'fake_backend.dart';
import 'fake_native_bridge.dart';
import 'fake_services.dart';
import 'in_memory_secure_storage.dart';

/// Overrides that put every service on in-memory fakes. Use in widget tests
/// and the component gallery:
///
/// ```dart
/// final backend = FakeBackend.seeded();
/// ProviderScope(overrides: fakeServiceOverrides(backend: backend), child: ...)
/// ```
///
/// Pass [secureStorage] with a pre-set PIN by calling
/// `ParentSecurityService(storage, ...).setupPin(...)` first, or leave it
/// empty for a first-launch flow.
List<Override> fakeServiceOverrides({
  FakeBackend? backend,
  FakeNativeBridge? bridge,
  InMemorySecureStorage? secureStorage,
}) {
  final b = backend ?? FakeBackend();
  final downloads = FakeDownloadService(b);
  final kiosk = FakeKioskService(b);
  final storage = secureStorage ?? InMemorySecureStorage();
  return [
    fakeBackendProvider.overrideWithValue(b),
    nativeBridgeProvider.overrideWithValue(bridge ?? FakeNativeBridge()),
    parentSecurityServiceProvider.overrideWithValue(ParentSecurityService(
      storage,
      const WallSecurityClock(),
      fastTestHasher,
    )),
    settingsServiceProvider.overrideWithValue(FakeSettingsService(b)),
    downloadServiceProvider.overrideWithValue(downloads),
    contentServiceProvider.overrideWithValue(FakeContentService(b, downloads)),
    playbackServiceProvider.overrideWithValue(FakePlaybackService(b)),
    catalogServiceProvider.overrideWithValue(FakeCatalogService(b)),
    kioskServiceProvider.overrideWithValue(kiosk),
    sessionServiceProvider.overrideWithValue(FakeSessionService(b, kiosk)),
    billingServiceProvider.overrideWithValue(FakeBillingService(b)),
    reportsServiceProvider.overrideWithValue(FakeReportsService(b)),
    profilesServiceProvider.overrideWithValue(FakeProfilesService(b)),
  ];
}

/// Cheap PIN hasher for tests (runs inline, 1000 iterations).
const PinHasher fastTestHasher = PinHasher(iterations: 1000, useIsolate: false);

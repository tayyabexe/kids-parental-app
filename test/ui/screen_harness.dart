// Pumps one screen with Core's in-memory fakes, the bundled fonts and a
// minimal GoRouter, so screens render exactly as in the app.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_backend.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_overrides.dart';
import 'package:kids_cartoon_hub/core/services/fakes/in_memory_secure_storage.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/features/auth/data/parent_security_service.dart'
    show WallSecurityClock;
import 'package:kids_cartoon_hub/core/theme/parent_theme.dart';
import 'package:kids_cartoon_hub/features/player/presentation/player_engine.dart';
import 'package:kids_cartoon_hub/ui/components/thumbnail.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'harness.dart';

class ScreenEnv {
  ScreenEnv(this.backend, this.container);
  final FakeBackend backend;
  final ProviderContainer container;
  T read<T>(ProviderListenable<T> p) => container.read(p);
}

/// Fake player engine: no platform video, shows generated art.
class FakePlayerEngine extends ChangeNotifier implements KidsPlayerEngine {
  FakePlayerEngine(this.path);
  final String path;
  bool _playing = false;
  Duration _pos = const Duration(minutes: 1, seconds: 12);

  @override
  Future<void> initialize() async {}
  @override
  Duration get position => _pos;
  @override
  Duration get duration => const Duration(minutes: 4);
  @override
  bool get isPlaying => _playing;
  @override
  bool get isInitialized => true;
  @override
  bool get hasError => false;
  @override
  double get aspectRatio => 16 / 9;
  @override
  Future<void> play() async {
    _playing = true;
    notifyListeners();
  }

  @override
  Future<void> pause() async {
    _playing = false;
    notifyListeners();
  }

  @override
  Future<void> seekTo(Duration position) async {
    _pos = position;
    notifyListeners();
  }

  @override
  Widget buildView() => ThumbnailArt(seed: path, icon: Icons.pets_rounded);

  @override
  Future<void> dispose() async => super.dispose();
}

Future<ScreenEnv> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  FakeBackend? backend,
  Size size = kPhoneSize,
  double textScale = 1,
  bool seeded = true,
  bool premium = false,
  InMemorySecureStorage? storage,
  Future<void> Function(ProviderContainer c, FakeBackend b)? setup,
  Duration settle = const Duration(milliseconds: 400),
}) async {
  await loadAppFonts();
  setPhoneSize(tester, size: size);
  final b =
      backend ??
      (seeded
          ? FakeBackend.seeded(premium: premium)
          : FakeBackend(premium: premium));
  final container = ProviderContainer(
    overrides: [
      ...fakeServiceOverrides(backend: b, secureStorage: storage),
      playerEngineFactoryProvider.overrideWithValue(FakePlayerEngine.new),
    ],
  );
  addTearDown(container.dispose);
  if (setup != null) {
    await tester.runAsync(() => setup(container, b));
  }
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => screen)],
    errorBuilder: (_, s) =>
        Scaffold(body: Center(child: Text('route:${s.uri}'))),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: screenshotFrame(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: ParentTheme.themeData,
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
          ),
        ),
      ),
    ),
  );
  // Let fake streams deliver.
  for (var i = 0; i < 6; i++) {
    await tester.pump(settle ~/ 6);
  }
  return ScreenEnv(b, container);
}

/// Stops fake timers so the test ends cleanly.
Future<void> finish(WidgetTester tester, ScreenEnv env) async {
  env.backend.dispose();
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

/// Secure storage that already holds PIN 1234 (and onboarding done).
Future<InMemorySecureStorage> storageWithPin() async {
  final storage = InMemorySecureStorage();
  final svc = ParentSecurityService(
    storage,
    const WallSecurityClock(),
    fastTestHasher,
  );
  await svc.setupPin(pin: '1234', hint: 'test hint');
  await svc.setOnboardingComplete();
  return storage;
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/features/auth/data/parent_security_service.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/auth_notifier.dart';

// ---------------------------------------------------------------------------
// Minimal in-memory fake for FlutterSecureStorage (duplicated to avoid
// cross-package imports in tests)
// ---------------------------------------------------------------------------
class _FakeStorage implements FlutterSecureStorage {
  final Map<String, String> _store = {};

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _store[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _store.remove(key);
    } else {
      _store[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _store.remove(key);

  @override
  Future<Map<String, String>> readAll({
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      Map.unmodifiable(_store);

  @override
  Future<void> deleteAll({
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _store.clear();

  @override
  Future<bool> containsKey({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _store.containsKey(key);

  @override
  AndroidOptions get aOptions => const AndroidOptions();
  @override
  IOSOptions get iOptions => const IOSOptions();
  @override
  LinuxOptions get lOptions => const LinuxOptions();
  @override
  MacOsOptions get mOptions => const MacOsOptions();
  @override
  WebOptions get webOptions => const WebOptions();
  @override
  WindowsOptions get wOptions => const WindowsOptions();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ---------------------------------------------------------------------------
// Helper: build a ProviderContainer with a fake security service
// ---------------------------------------------------------------------------
ProviderContainer _makeContainer({ParentSecurityService? service}) {
  final svc = service ?? ParentSecurityService(_FakeStorage());
  return ProviderContainer(
    overrides: [
      parentSecurityServiceProvider.overrideWithValue(svc),
    ],
  );
}

void main() {
  group('AuthNotifier', () {
    test('initial state is unconfigured when no PIN set up', () async {
      final container = _makeContainer();
      addTearDown(container.dispose);

      final state = await container.read(authNotifierProvider.future);
      expect(state.status, equals(AuthStatus.unconfigured));
    });

    test('initial state is unauthenticated when PIN already exists', () async {
      final svc = ParentSecurityService(_FakeStorage());
      await svc.setupPin(pin: '1234', hint: '');

      final container = _makeContainer(service: svc);
      addTearDown(container.dispose);

      final state = await container.read(authNotifierProvider.future);
      expect(state.status, equals(AuthStatus.unauthenticated));
    });

    test('verifyPin transitions to authenticated on correct PIN', () async {
      final svc = ParentSecurityService(_FakeStorage());
      await svc.setupPin(pin: '4321', hint: '');

      final container = _makeContainer(service: svc);
      addTearDown(container.dispose);

      // Wait for initial build
      await container.read(authNotifierProvider.future);

      final success = await container
          .read(authNotifierProvider.notifier)
          .verifyPin('4321');
      expect(success, isTrue);

      final state = await container.read(authNotifierProvider.future);
      expect(state.status, equals(AuthStatus.authenticated));
    });

    test('verifyPin stays unauthenticated on wrong PIN', () async {
      final svc = ParentSecurityService(_FakeStorage());
      await svc.setupPin(pin: '4321', hint: '');

      final container = _makeContainer(service: svc);
      addTearDown(container.dispose);

      await container.read(authNotifierProvider.future);

      final success = await container
          .read(authNotifierProvider.notifier)
          .verifyPin('9999');
      expect(success, isFalse);

      final state = await container.read(authNotifierProvider.future);
      expect(state.status, equals(AuthStatus.unauthenticated));
      expect(state.failedAttempts, equals(1));
    });

    test('setupPin transitions to authenticated', () async {
      final container = _makeContainer();
      addTearDown(container.dispose);

      await container.read(authNotifierProvider.future);

      await container
          .read(authNotifierProvider.notifier)
          .setupPin(pin: '1111', hint: 'test hint');

      final state = await container.read(authNotifierProvider.future);
      expect(state.status, equals(AuthStatus.authenticated));
    });

    test('signOut transitions from authenticated to unauthenticated', () async {
      final svc = ParentSecurityService(_FakeStorage());
      await svc.setupPin(pin: '1234', hint: '');

      final container = _makeContainer(service: svc);
      addTearDown(container.dispose);

      await container.read(authNotifierProvider.future);
      await container.read(authNotifierProvider.notifier).verifyPin('1234');

      var state = await container.read(authNotifierProvider.future);
      expect(state.status, equals(AuthStatus.authenticated));

      container.read(authNotifierProvider.notifier).signOut();
      state = await container.read(authNotifierProvider.future);
      expect(state.status, equals(AuthStatus.unauthenticated));
    });

    test('changePin returns true and updates state on correct current PIN',
        () async {
      final svc = ParentSecurityService(_FakeStorage());
      await svc.setupPin(pin: '1234', hint: 'old');

      final container = _makeContainer(service: svc);
      addTearDown(container.dispose);

      await container.read(authNotifierProvider.future);

      final success = await container
          .read(authNotifierProvider.notifier)
          .changePin(currentPin: '1234', newPin: '5678', newHint: 'new');
      expect(success, isTrue);

      // Verify new PIN works
      final result = await svc.verifyPin('5678');
      expect(result, isA<PinVerifySuccess>());
    });

    test('changePin returns false with wrong current PIN', () async {
      final svc = ParentSecurityService(_FakeStorage());
      await svc.setupPin(pin: '1234', hint: '');

      final container = _makeContainer(service: svc);
      addTearDown(container.dispose);

      await container.read(authNotifierProvider.future);

      final success = await container
          .read(authNotifierProvider.notifier)
          .changePin(currentPin: '0000', newPin: '5678');
      expect(success, isFalse);
    });

    test('showHint flag is true after 3 failed verifications', () async {
      final svc = ParentSecurityService(_FakeStorage());
      await svc.setupPin(pin: '1234', hint: 'test');

      final container = _makeContainer(service: svc);
      addTearDown(container.dispose);

      await container.read(authNotifierProvider.future);

      for (int i = 0; i < 3; i++) {
        await container
            .read(authNotifierProvider.notifier)
            .verifyPin('9999');
      }

      final state = await container.read(authNotifierProvider.future);
      expect(state.showHint, isTrue);
    });

    test('lockout status is set after 5 failed verifications', () async {
      final svc = ParentSecurityService(_FakeStorage());
      await svc.setupPin(pin: '1234', hint: '');

      final container = _makeContainer(service: svc);
      addTearDown(container.dispose);

      await container.read(authNotifierProvider.future);

      for (int i = 0; i < 5; i++) {
        await container
            .read(authNotifierProvider.notifier)
            .verifyPin('9999');
      }

      final state = await container.read(authNotifierProvider.future);
      expect(state.status, equals(AuthStatus.lockedOut));
      expect(state.remainingLockoutSeconds, greaterThan(0));
    });
  });
}


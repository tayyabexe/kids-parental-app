import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_overrides.dart';
import 'package:kids_cartoon_hub/core/services/fakes/in_memory_secure_storage.dart';
import 'package:kids_cartoon_hub/features/auth/data/parent_security_service.dart';
import 'package:kids_cartoon_hub/features/auth/data/pbkdf2.dart';

String _hex(List<int> b) =>
    b.map((e) => e.toRadixString(16).padLeft(2, '0')).join();

class _ScriptedClock implements SecurityClock {
  DateTime wall = DateTime(2026, 12, 26, 10);
  int? elapsed = 5000000;
  int? boot = 7;
  @override
  DateTime now() => wall;
  @override
  Future<int?> elapsedRealtimeMs() async => elapsed;
  @override
  Future<int?> bootCount() async => boot;
  void advance(Duration d) {
    wall = wall.add(d);
    if (elapsed != null) elapsed = elapsed! + d.inMilliseconds;
  }
}

void main() {
  group('pbkdf2HmacSha256 (RFC 7914 §11 vectors)', () {
    test('passwd / salt / c=1', () {
      final out = pbkdf2HmacSha256(
          password: utf8.encode('passwd'),
          salt: utf8.encode('salt'),
          iterations: 1,
          keyLength: 64);
      expect(
          _hex(out),
          '55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc'
          '49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783');
    });

    test('Password / NaCl / c=80000', () {
      final out = pbkdf2HmacSha256(
          password: utf8.encode('Password'),
          salt: utf8.encode('NaCl'),
          iterations: 80000,
          keyLength: 64);
      expect(
          _hex(out),
          '4ddcd8f60b98be21830cee5ef22701f9641a4418d04c0414aeff08876b34ab56'
          'a1d425a1225833549adb841b51c9b3176a272bdebba1d078478f62b397f33c8d');
    });

    test('long password (>64 bytes) is pre-hashed', () {
      final pw = List<int>.filled(100, 0x61);
      final a = pbkdf2HmacSha256(
          password: pw, salt: [1, 2, 3], iterations: 2, keyLength: 32);
      final b = pbkdf2HmacSha256(
          password: sha256.convert(pw).bytes,
          salt: [1, 2, 3],
          iterations: 2,
          keyLength: 32);
      expect(a, b);
    });
  });

  group('PinHasher', () {
    test('encodes scheme, iterations, salt and verifies', () async {
      const h = PinHasher(iterations: 2000, useIsolate: false);
      final enc = await h.hash('123456');
      expect(enc, startsWith(r'pbkdf2-sha256$2000$'));
      expect(enc.contains('123456'), isFalse);
      expect(await h.verify('123456', enc), isTrue);
      expect(await h.verify('123457', enc), isFalse);
      expect(h.needsRehash(enc), isFalse);
      expect(const PinHasher(iterations: 4000).needsRehash(enc), isTrue);
    });

    test('two hashes of the same PIN use different salts', () async {
      const h = PinHasher(iterations: 10, useIsolate: false);
      expect(await h.hash('1111'), isNot(await h.hash('1111')));
    });

    test('default iterations are at least 100k', () {
      expect(PinHasher.defaultIterations, greaterThanOrEqualTo(100000));
    });
  });

  group('ParentSecurityService v2', () {
    late InMemorySecureStorage storage;
    late _ScriptedClock clock;
    late ParentSecurityService svc;

    setUp(() {
      storage = InMemorySecureStorage();
      clock = _ScriptedClock();
      svc = ParentSecurityService(storage, clock, fastTestHasher);
    });

    test('accepts 4, 5 and 6 digit PINs, rejects others', () async {
      for (final pin in ['1234', '12345', '123456']) {
        await svc.setupPin(pin: pin);
        expect(await svc.verifyPin(pin), isA<PinVerifySuccess>());
      }
      for (final bad in ['123', '1234567', '12a4', '-123', ' 1234', '']) {
        expect(() => svc.setupPin(pin: bad), throwsArgumentError, reason: bad);
      }
    });

    test('stores only a versioned PBKDF2 hash', () async {
      await svc.setupPin(pin: '482913', hint: 'cat');
      final values = storage.store.values.join('|');
      expect(values.contains('482913'), isFalse);
      expect(storage.store['parent_pin_hash_v2'], startsWith('pbkdf2-sha256\$'));
    });

    test('legacy salted SHA-256 hash verifies and is upgraded', () async {
      const salt = 'c2FsdHNhbHQ=';
      final legacy =
          sha256.convert(utf8.encode('$salt:2468:$salt')).toString();
      storage.store['parent_pin_hash'] = legacy;
      storage.store['parent_pin_salt'] = salt;
      expect(await svc.isPinConfigured(), isTrue);
      expect(await svc.verifyPin('1111'), isA<PinVerifyIncorrect>());
      expect(storage.store.containsKey('parent_pin_hash_v2'), isFalse);
      expect(await svc.verifyPin('2468'), isA<PinVerifySuccess>());
      expect(storage.store.containsKey('parent_pin_hash'), isFalse);
      expect(storage.store.containsKey('parent_pin_salt'), isFalse);
      expect(storage.store['parent_pin_hash_v2'], startsWith('pbkdf2-sha256'));
      expect(await svc.verifyPin('2468'), isA<PinVerifySuccess>());
    });

    test('low-iteration hash is rehashed on success', () async {
      final weak = ParentSecurityService(
          storage, clock, const PinHasher(iterations: 10, useIsolate: false));
      await weak.setupPin(pin: '1357');
      expect(storage.store['parent_pin_hash_v2'], contains(r'$10$'));
      expect(await svc.verifyPin('1357'), isA<PinVerifySuccess>());
      expect(storage.store['parent_pin_hash_v2'], contains(r'$1000$'));
    });

    Future<void> failTimes(int n) async {
      for (var i = 0; i < n; i++) {
        await svc.verifyPin('0000');
      }
    }

    test('5 failures: 30 s cooldown, then doubling, capped at 15 min',
        () async {
      await svc.setupPin(pin: '9876');
      await failTimes(4);
      final fifth = await svc.verifyPin('0000');
      expect(fifth, isA<PinVerifyLockedOut>());
      expect((fifth as PinVerifyLockedOut).remainingSeconds, 30);
      clock.advance(const Duration(seconds: 31));
      final sixth = await svc.verifyPin('0000') as PinVerifyLockedOut;
      expect(sixth.remainingSeconds, 60);
      var last = 0;
      for (var i = 0; i < 8; i++) {
        clock.advance(const Duration(minutes: 16));
        last = (await svc.verifyPin('0000') as PinVerifyLockedOut)
            .remainingSeconds;
      }
      expect(last, ParentSecurityService.maxLockoutSeconds);
      clock.advance(const Duration(minutes: 16));
      expect(await svc.verifyPin('9876'), isA<PinVerifySuccess>());
      expect(await svc.failedAttempts(), 0);
    });

    test('attemptsBeforeLockout counts down', () async {
      await svc.setupPin(pin: '9876');
      final r = await svc.verifyPin('1') as PinVerifyIncorrect;
      expect(r.attemptsBeforeLockout, 4);
    });

    test('moving the wall clock forward does not end the cooldown', () async {
      await svc.setupPin(pin: '9876');
      await failTimes(5);
      clock.wall = clock.wall.add(const Duration(days: 1));
      expect(await svc.getRemainingLockoutSeconds(), 30);
      expect(await svc.verifyPin('9876'), isA<PinVerifyLockedOut>());
      clock.elapsed = clock.elapsed! + 30000;
      expect(await svc.getRemainingLockoutSeconds(), 0);
    });

    test('moving the wall clock back does not extend past the cooldown',
        () async {
      clock.elapsed = null;
      clock.boot = null;
      await svc.setupPin(pin: '9876');
      await failTimes(5);
      clock.wall = clock.wall.subtract(const Duration(days: 3));
      expect(await svc.getRemainingLockoutSeconds(), lessThanOrEqualTo(30));
    });

    test('after a reboot the wall clock is used', () async {
      await svc.setupPin(pin: '9876');
      await failTimes(5);
      clock.boot = 8;
      clock.elapsed = 1000;
      clock.wall = clock.wall.add(const Duration(seconds: 10));
      expect(await svc.getRemainingLockoutSeconds(), 20);
    });

    test('onboarding flag', () async {
      expect(await svc.isOnboardingComplete(), isFalse);
      await svc.setOnboardingComplete();
      expect(await svc.isOnboardingComplete(), isTrue);
    });
  });
}

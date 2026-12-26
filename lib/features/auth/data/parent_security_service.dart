import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'pbkdf2.dart';

sealed class PinVerifyResult {
  const PinVerifyResult();
}

class PinVerifySuccess extends PinVerifyResult {
  const PinVerifySuccess();
}

class PinVerifyIncorrect extends PinVerifyResult {
  final int failedAttempts;
  final bool showHint;

  /// Wrong tries left before the next cooldown starts.
  final int attemptsBeforeLockout;

  const PinVerifyIncorrect({
    required this.failedAttempts,
    required this.showHint,
    this.attemptsBeforeLockout = 0,
  });
}

class PinVerifyLockedOut extends PinVerifyResult {
  final int remainingSeconds;
  const PinVerifyLockedOut({required this.remainingSeconds});
}

/// Time sources for the lockout. On Android the monotonic values come from
/// the native bridge (`SystemClock.elapsedRealtime()` and the boot count), so
/// moving the wall clock does not shorten a cooldown within one boot.
abstract interface class SecurityClock {
  DateTime now();
  Future<int?> elapsedRealtimeMs();
  Future<int?> bootCount();
}

/// Wall clock only (tests, non-Android).
class WallSecurityClock implements SecurityClock {
  const WallSecurityClock();
  @override
  DateTime now() => DateTime.now();
  @override
  Future<int?> elapsedRealtimeMs() async => null;
  @override
  Future<int?> bootCount() async => null;
}

/// Hashes PINs with PBKDF2-HMAC-SHA256.
class PinHasher {
  const PinHasher({this.iterations = defaultIterations, this.useIsolate = true});

  /// OWASP 2023 guidance for PBKDF2-HMAC-SHA256 is 600k for passwords; a
  /// 4-6 digit PIN cannot be protected by hashing alone (10^6 guesses), so
  /// the real protection is the Keystore-encrypted storage plus the lockout.
  /// 120k keeps verification under ~1 s on low-end phones.
  static const int defaultIterations = 120000;
  static const String scheme = 'pbkdf2-sha256';

  final int iterations;
  final bool useIsolate;

  /// Returns `pbkdf2-sha256$<iterations>$<salt b64>$<hash b64>`.
  Future<String> hash(String pin, {List<int>? salt}) async {
    final s = salt ?? _randomBytes(16);
    final digest = await _derive(pin, s, iterations);
    return '$scheme\$$iterations\$${base64Url.encode(s)}\$${base64Url.encode(digest)}';
  }

  /// Constant-time check of [pin] against an encoded hash.
  Future<bool> verify(String pin, String encoded) async {
    final parts = encoded.split(r'$');
    if (parts.length != 4 || parts[0] != scheme) return false;
    final iters = int.tryParse(parts[1]);
    if (iters == null || iters < 1) return false;
    final salt = base64Url.decode(parts[2]);
    final expected = base64Url.decode(parts[3]);
    final actual = await _derive(pin, salt, iters);
    return _constantTimeEquals(actual, expected);
  }

  /// True when [encoded] uses fewer iterations than this hasher.
  bool needsRehash(String encoded) {
    final parts = encoded.split(r'$');
    if (parts.length != 4 || parts[0] != scheme) return true;
    return (int.tryParse(parts[1]) ?? 0) < iterations;
  }

  Future<List<int>> _derive(String pin, List<int> salt, int iters) {
    List<int> run() => pbkdf2HmacSha256(
          password: utf8.encode(pin),
          salt: salt,
          iterations: iters,
          keyLength: 32,
        );
    return useIsolate ? Isolate.run(run) : Future.value(run());
  }

  static List<int> _randomBytes(int n) {
    final r = Random.secure();
    return List<int>.generate(n, (_) => r.nextInt(256));
  }
}

bool _constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

/// Parent PIN storage, verification and brute-force cooldown (AUTH-01..05).
///
/// * PIN: 4 to 6 digits, stored only as a PBKDF2 hash (with a random 16-byte
///   salt and a version tag) in Keystore-backed secure storage.
/// * Legacy salted SHA-256 hashes from the first build are verified and then
///   transparently upgraded.
/// * After 5 wrong tries: 30 s cooldown, doubling on each further wrong try,
///   capped at 15 minutes.
class ParentSecurityService {
  ParentSecurityService([
    FlutterSecureStorage? storage,
    SecurityClock clock = const WallSecurityClock(),
    PinHasher hasher = const PinHasher(),
  ])  : _storage = storage ?? defaultStorage,
        _clock = clock,
        _hasher = hasher;

  static const FlutterSecureStorage defaultStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: true,
    ),
  );

  final FlutterSecureStorage _storage;
  final SecurityClock _clock;
  final PinHasher _hasher;

  static const int minPinLength = 4;
  static const int maxPinLength = 6;
  static const int maxAttemptsBeforeLockout = 5;
  static const int showHintAfter = 3;
  static const int baseLockoutSeconds = 30;
  static const int maxLockoutSeconds = 15 * 60;

  static const String _keyPinHashV2 = 'parent_pin_hash_v2';
  static const String _keyLegacyHash = 'parent_pin_hash';
  static const String _keyLegacySalt = 'parent_pin_salt';
  static const String _keyPinHint = 'parent_pin_hint';
  static const String _keyFailedAttempts = 'failed_attempts_count';
  static const String _keyLockoutUntil = 'lockout_until_timestamp_ms';
  static const String _keyLockoutUntilElapsed = 'lockout_until_elapsed_ms';
  static const String _keyLockoutBoot = 'lockout_boot_count';
  static const String _keyLockoutDuration = 'lockout_duration_ms';
  static const String _keyLockoutMultiplier = 'lockout_multiplier';
  static const String _keyOnboardingComplete = 'onboarding_complete';

  static final RegExp _pinPattern = RegExp(r'^\d{4,6}$');

  /// Whether [pin] is 4 to 6 digits.
  static bool isValidPin(String pin) => _pinPattern.hasMatch(pin);

  Future<bool> isPinConfigured() async {
    final v2 = await _storage.read(key: _keyPinHashV2);
    if (v2 != null && v2.isNotEmpty) return true;
    final legacy = await _storage.read(key: _keyLegacyHash);
    return legacy != null && legacy.isNotEmpty;
  }

  Future<bool> isOnboardingComplete() async =>
      (await _storage.read(key: _keyOnboardingComplete)) == 'true';

  Future<void> setOnboardingComplete([bool complete = true]) => complete
      ? _storage.write(key: _keyOnboardingComplete, value: 'true')
      : _storage.delete(key: _keyOnboardingComplete);

  /// Stores a new PIN (4 to 6 digits). Throws [ArgumentError] otherwise.
  Future<void> setupPin({required String pin, String hint = ''}) async {
    if (!isValidPin(pin)) {
      throw ArgumentError('PIN must be 4 to 6 digits.');
    }
    final encoded = await _hasher.hash(pin);
    await _storage.write(key: _keyPinHashV2, value: encoded);
    await _storage.delete(key: _keyLegacyHash);
    await _storage.delete(key: _keyLegacySalt);
    await _storage.write(key: _keyPinHint, value: hint.trim());
    await _resetLockoutState();
  }

  Future<PinVerifyResult> verifyPin(String enteredPin) async {
    final lockoutSeconds = await getRemainingLockoutSeconds();
    if (lockoutSeconds > 0) {
      return PinVerifyLockedOut(remainingSeconds: lockoutSeconds);
    }

    final matches = await _matches(enteredPin);
    if (matches) {
      await _resetLockoutState();
      return const PinVerifySuccess();
    }

    final currentFails = await _getFailedAttempts() + 1;
    await _storage.write(
        key: _keyFailedAttempts, value: currentFails.toString());

    if (currentFails >= maxAttemptsBeforeLockout) {
      final multiplier = await _getLockoutMultiplier();
      final seconds =
          (baseLockoutSeconds * multiplier).clamp(baseLockoutSeconds, maxLockoutSeconds);
      await _startLockout(Duration(seconds: seconds));
      final next = (multiplier * 2).clamp(1, maxLockoutSeconds ~/ baseLockoutSeconds);
      await _storage.write(key: _keyLockoutMultiplier, value: next.toString());
      return PinVerifyLockedOut(remainingSeconds: seconds);
    }

    return PinVerifyIncorrect(
      failedAttempts: currentFails,
      showHint: currentFails >= showHintAfter,
      attemptsBeforeLockout: maxAttemptsBeforeLockout - currentFails,
    );
  }

  /// Seconds left in the current cooldown, 0 when none.
  ///
  /// Within one boot the monotonic clock decides, so moving the wall clock
  /// forward does not end a cooldown early. After a reboot the wall clock is
  /// used, but never for longer than the cooldown's own length (so moving the
  /// clock backwards cannot lock the parent out for hours).
  Future<int> getRemainingLockoutSeconds() async {
    final untilStr = await _storage.read(key: _keyLockoutUntil);
    if (untilStr == null) return 0;
    final untilWall = int.tryParse(untilStr) ?? 0;
    final durationMs =
        int.tryParse(await _storage.read(key: _keyLockoutDuration) ?? '') ??
            maxLockoutSeconds * 1000;

    int remainingMs;
    final untilElapsed =
        int.tryParse(await _storage.read(key: _keyLockoutUntilElapsed) ?? '');
    final lockBoot =
        int.tryParse(await _storage.read(key: _keyLockoutBoot) ?? '');
    final nowElapsed = await _clock.elapsedRealtimeMs();
    final nowBoot = await _clock.bootCount();
    bool sameBoot = false;
    if (untilElapsed != null && nowElapsed != null) {
      if (lockBoot != null && nowBoot != null) {
        sameBoot = lockBoot == nowBoot;
      } else {
        // No boot count: a reboot shows as elapsed time below the start.
        sameBoot = nowElapsed >= untilElapsed - durationMs;
      }
    }

    if (sameBoot) {
      remainingMs = untilElapsed! - nowElapsed!;
    } else {
      remainingMs = untilWall - _clock.now().millisecondsSinceEpoch;
    }
    remainingMs = remainingMs.clamp(0, durationMs);
    if (remainingMs <= 0) return 0;
    return (remainingMs / 1000).ceil();
  }

  Future<String?> getPinHint() async {
    final hint = await _storage.read(key: _keyPinHint);
    return (hint == null || hint.isEmpty) ? null : hint;
  }

  /// Wrong tries since the last success.
  Future<int> failedAttempts() => _getFailedAttempts();

  Future<bool> changePin({
    required String currentPin,
    required String newPin,
    String? newHint,
  }) async {
    if (!isValidPin(newPin)) {
      throw ArgumentError('PIN must be 4 to 6 digits.');
    }
    final verifyResult = await verifyPin(currentPin);
    if (verifyResult is! PinVerifySuccess) {
      return false;
    }
    final currentHint = await getPinHint() ?? '';
    await setupPin(pin: newPin, hint: newHint ?? currentHint);
    return true;
  }

  Future<bool> _matches(String enteredPin) async {
    final v2 = await _storage.read(key: _keyPinHashV2);
    if (v2 != null && v2.isNotEmpty) {
      final ok = await _hasher.verify(enteredPin, v2);
      if (ok && _hasher.needsRehash(v2)) {
        await _storage.write(
            key: _keyPinHashV2, value: await _hasher.hash(enteredPin));
      }
      return ok;
    }

    final legacyHash = await _storage.read(key: _keyLegacyHash);
    final legacySalt = await _storage.read(key: _keyLegacySalt);
    if (legacyHash == null || legacySalt == null) {
      throw StateError('Parent PIN is not configured.');
    }
    final computed =
        sha256.convert(utf8.encode('$legacySalt:$enteredPin:$legacySalt'));
    final ok = _constantTimeEquals(
        utf8.encode(computed.toString()), utf8.encode(legacyHash));
    if (ok) {
      // Upgrade the legacy salted SHA-256 hash to PBKDF2.
      await _storage.write(
          key: _keyPinHashV2, value: await _hasher.hash(enteredPin));
      await _storage.delete(key: _keyLegacyHash);
      await _storage.delete(key: _keyLegacySalt);
    }
    return ok;
  }

  Future<void> _startLockout(Duration d) async {
    final nowWall = _clock.now().millisecondsSinceEpoch;
    await _storage.write(
        key: _keyLockoutUntil, value: (nowWall + d.inMilliseconds).toString());
    await _storage.write(
        key: _keyLockoutDuration, value: d.inMilliseconds.toString());
    final elapsed = await _clock.elapsedRealtimeMs();
    if (elapsed != null) {
      await _storage.write(
          key: _keyLockoutUntilElapsed,
          value: (elapsed + d.inMilliseconds).toString());
    } else {
      await _storage.delete(key: _keyLockoutUntilElapsed);
    }
    final boot = await _clock.bootCount();
    if (boot != null) {
      await _storage.write(key: _keyLockoutBoot, value: boot.toString());
    } else {
      await _storage.delete(key: _keyLockoutBoot);
    }
  }

  Future<int> _getFailedAttempts() async {
    final str = await _storage.read(key: _keyFailedAttempts);
    return int.tryParse(str ?? '0') ?? 0;
  }

  Future<int> _getLockoutMultiplier() async {
    final str = await _storage.read(key: _keyLockoutMultiplier);
    return int.tryParse(str ?? '1') ?? 1;
  }

  Future<void> _resetLockoutState() async {
    await _storage.delete(key: _keyFailedAttempts);
    await _storage.delete(key: _keyLockoutUntil);
    await _storage.delete(key: _keyLockoutUntilElapsed);
    await _storage.delete(key: _keyLockoutBoot);
    await _storage.delete(key: _keyLockoutDuration);
    await _storage.delete(key: _keyLockoutMultiplier);
  }
}

import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

sealed class PinVerifyResult {
  const PinVerifyResult();
}

class PinVerifySuccess extends PinVerifyResult {
  const PinVerifySuccess();
}

class PinVerifyIncorrect extends PinVerifyResult {
  final int failedAttempts;
  final bool showHint;

  const PinVerifyIncorrect({
    required this.failedAttempts,
    required this.showHint,
  });
}

class PinVerifyLockedOut extends PinVerifyResult {
  final int remainingSeconds;

  const PinVerifyLockedOut({required this.remainingSeconds});
}

class ParentSecurityService {
  final FlutterSecureStorage _storage;

  static const String _keyPinHash = 'parent_pin_hash';
  static const String _keyPinSalt = 'parent_pin_salt';
  static const String _keyPinHint = 'parent_pin_hint';
  static const String _keyFailedAttempts = 'failed_attempts_count';
  static const String _keyLockoutUntil = 'lockout_until_timestamp_ms';
  static const String _keyLockoutMultiplier = 'lockout_multiplier';

  ParentSecurityService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                resetOnError: true,
              ),
            );

  Future<bool> isPinConfigured() async {
    final hash = await _storage.read(key: _keyPinHash);
    return hash != null && hash.isNotEmpty;
  }

  Future<void> setupPin({required String pin, required String hint}) async {
    if (pin.length != 4 || int.tryParse(pin) == null) {
      throw ArgumentError('PIN must be exactly 4 numeric digits.');
    }

    final salt = _generateSalt();
    final hash = _hashPin(pin, salt);

    await _storage.write(key: _keyPinHash, value: hash);
    await _storage.write(key: _keyPinSalt, value: salt);
    await _storage.write(key: _keyPinHint, value: hint.trim());
    await _resetLockoutState();
  }

  Future<PinVerifyResult> verifyPin(String enteredPin) async {
    // 1. Check if locked out
    final lockoutSeconds = await getRemainingLockoutSeconds();
    if (lockoutSeconds > 0) {
      return PinVerifyLockedOut(remainingSeconds: lockoutSeconds);
    }

    final storedHash = await _storage.read(key: _keyPinHash);
    final storedSalt = await _storage.read(key: _keyPinSalt);

    if (storedHash == null || storedSalt == null) {
      throw StateError('Parent PIN is not configured.');
    }

    final computedHash = _hashPin(enteredPin, storedSalt);

    if (computedHash == storedHash) {
      await _resetLockoutState();
      return const PinVerifySuccess();
    } else {
      final currentFails = await _getFailedAttempts() + 1;
      await _storage.write(key: _keyFailedAttempts, value: currentFails.toString());

      if (currentFails >= 5) {
        // Progressive lockout: 30s base, doubling for subsequent failures
        final multiplier = await _getLockoutMultiplier();
        final lockoutDurationSeconds = (30 * multiplier).clamp(30, 300);

        final nowMs = DateTime.now().millisecondsSinceEpoch;
        final lockoutUntilMs = nowMs + (lockoutDurationSeconds * 1000);

        await _storage.write(key: _keyLockoutUntil, value: lockoutUntilMs.toString());
        await _storage.write(key: _keyLockoutMultiplier, value: (multiplier * 2).toString());

        return PinVerifyLockedOut(remainingSeconds: lockoutDurationSeconds);
      }

      return PinVerifyIncorrect(
        failedAttempts: currentFails,
        showHint: currentFails >= 3,
      );
    }
  }

  Future<int> getRemainingLockoutSeconds() async {
    final lockoutStr = await _storage.read(key: _keyLockoutUntil);
    if (lockoutStr == null) return 0;

    final lockoutUntilMs = int.tryParse(lockoutStr) ?? 0;
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    if (nowMs < lockoutUntilMs) {
      return ((lockoutUntilMs - nowMs) / 1000).ceil();
    }
    return 0;
  }

  Future<String?> getPinHint() async {
    return await _storage.read(key: _keyPinHint);
  }

  Future<bool> changePin({
    required String currentPin,
    required String newPin,
    String? newHint,
  }) async {
    final verifyResult = await verifyPin(currentPin);
    if (verifyResult is! PinVerifySuccess) {
      return false;
    }

    final currentHint = await getPinHint() ?? '';
    await setupPin(pin: newPin, hint: newHint ?? currentHint);
    return true;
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
    await _storage.delete(key: _keyLockoutMultiplier);
  }

  String _generateSalt() {
    final random = Random.secure();
    final saltBytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(saltBytes);
  }

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin:$salt');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}


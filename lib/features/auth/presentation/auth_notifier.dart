import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/parent_access.dart';
import '../../../core/services/providers.dart';
import '../data/parent_security_service.dart';

// ---------------------------------------------------------------------------
// Provider for ParentSecurityService
// ---------------------------------------------------------------------------

/// PIN storage and verification. Override in tests with an in-memory
/// storage (see `InMemorySecureStorage` in core/services/fakes) and
/// `PinHasher(iterations: 1000, useIsolate: false)` for speed.
final parentSecurityServiceProvider = Provider<ParentSecurityService>((ref) {
  return ParentSecurityService(
    ParentSecurityService.defaultStorage,
    NativeSecurityClock(ref.watch(nativeBridgeProvider)),
  );
});

// ---------------------------------------------------------------------------
// Auth State
// ---------------------------------------------------------------------------

enum AuthStatus {
  /// No PIN has been set up yet — route to PinSetupScreen.
  unconfigured,

  /// A PIN exists and the user has not authenticated this session.
  unauthenticated,

  /// The user is currently locked out due to too many failed attempts.
  lockedOut,

  /// The parent has authenticated successfully this session.
  authenticated,
}

class AuthState {
  const AuthState({
    required this.status,
    this.failedAttempts = 0,
    this.remainingLockoutSeconds = 0,
    this.showHint = false,
    this.errorMessage,
    this.attemptsBeforeLockout = ParentSecurityService.maxAttemptsBeforeLockout,
  });

  final AuthStatus status;
  final int failedAttempts;
  final int remainingLockoutSeconds;
  final bool showHint;
  final String? errorMessage;

  /// Wrong tries left before the next cooldown.
  final int attemptsBeforeLockout;

  AuthState copyWith({
    AuthStatus? status,
    int? failedAttempts,
    int? remainingLockoutSeconds,
    bool? showHint,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      remainingLockoutSeconds:
          remainingLockoutSeconds ?? this.remainingLockoutSeconds,
      showHint: showHint ?? this.showHint,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  String toString() => 'AuthState(status: $status, '
      'failedAttempts: $failedAttempts, '
      'remainingLockoutSeconds: $remainingLockoutSeconds, '
      'showHint: $showHint)';
}

// ---------------------------------------------------------------------------
// AuthNotifier
// ---------------------------------------------------------------------------

class AuthNotifier extends AsyncNotifier<AuthState> {
  ParentSecurityService get _service =>
      ref.read(parentSecurityServiceProvider);

  @override
  Future<AuthState> build() async {
    final configured = await _service.isPinConfigured();
    if (!configured) {
      return const AuthState(status: AuthStatus.unconfigured);
    }

    final remaining = await _service.getRemainingLockoutSeconds();
    if (remaining > 0) {
      return AuthState(
        status: AuthStatus.lockedOut,
        remainingLockoutSeconds: remaining,
      );
    }

    return const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Attempt PIN verification. Updates state to reflect result.
  Future<bool> verifyPin(String pin) async {
    state = const AsyncLoading<AuthState>().copyWithPrevious(state);
    final current = await AsyncValue.guard(() => _service.verifyPin(pin));

    if (current.hasError) {
      state = AsyncError(current.error!, current.stackTrace!);
      return false;
    }

    final result = current.value!;
    switch (result) {
      case PinVerifySuccess():
        state = const AsyncData(AuthState(status: AuthStatus.authenticated));
        ref.read(parentSessionProvider.notifier).unlock();
        return true;

      case PinVerifyIncorrect(
          :final failedAttempts,
          :final showHint,
          :final attemptsBeforeLockout
        ):
        state = AsyncData(AuthState(
          status: AuthStatus.unauthenticated,
          failedAttempts: failedAttempts,
          showHint: showHint,
          attemptsBeforeLockout: attemptsBeforeLockout,
          errorMessage: 'Incorrect PIN. Try again.',
        ));
        return false;

      case PinVerifyLockedOut(:final remainingSeconds):
        state = AsyncData(AuthState(
          status: AuthStatus.lockedOut,
          remainingLockoutSeconds: remainingSeconds,
        ));
        return false;
    }
  }

  /// Complete initial PIN setup (4 to 6 digits). Unlocks the parent area.
  Future<void> setupPin({required String pin, String hint = ''}) async {
    state = const AsyncLoading<AuthState>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      await _service.setupPin(pin: pin, hint: hint);
      return const AuthState(status: AuthStatus.authenticated);
    });
    if (state.hasValue) ref.read(parentSessionProvider.notifier).unlock();
  }

  /// Re-reads the cooldown (call every second on a locked-out PIN screen).
  Future<void> refreshLockout() async {
    final remaining = await _service.getRemainingLockoutSeconds();
    final current = state.valueOrNull;
    if (remaining > 0) {
      state = AsyncData(AuthState(
        status: AuthStatus.lockedOut,
        remainingLockoutSeconds: remaining,
        failedAttempts: current?.failedAttempts ?? 0,
        showHint: current?.showHint ?? true,
      ));
    } else if (current?.status == AuthStatus.lockedOut) {
      state = AsyncData(AuthState(
        status: AuthStatus.unauthenticated,
        failedAttempts: current?.failedAttempts ?? 0,
        showHint: current?.showHint ?? true,
        attemptsBeforeLockout: 1,
      ));
    }
  }

  /// Change the existing PIN after verifying the current one.
  Future<bool> changePin({
    required String currentPin,
    required String newPin,
    String? newHint,
  }) async {
    state = const AsyncLoading<AuthState>().copyWithPrevious(state);
    final result = await AsyncValue.guard(() => _service.changePin(
          currentPin: currentPin,
          newPin: newPin,
          newHint: newHint,
        ));

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      return false;
    }

    if (result.value == true) {
      state = const AsyncData(AuthState(status: AuthStatus.authenticated));
      ref.read(parentSessionProvider.notifier).unlock();
      return true;
    } else {
      state = const AsyncData(AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Current PIN is incorrect.',
      ));
      return false;
    }
  }

  /// Log the parent out of the current session.
  void signOut() {
    state = const AsyncData(AuthState(status: AuthStatus.unauthenticated));
    ref.read(parentSessionProvider.notifier).lock();
  }

  /// Retrieve the stored hint text.
  Future<String?> getPinHint() => _service.getPinHint();
}

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);


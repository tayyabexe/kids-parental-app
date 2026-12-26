import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/parent_security_service.dart';

// ---------------------------------------------------------------------------
// Provider for ParentSecurityService
// ---------------------------------------------------------------------------

final parentSecurityServiceProvider = Provider<ParentSecurityService>((ref) {
  return ParentSecurityService();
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
  });

  final AuthStatus status;
  final int failedAttempts;
  final int remainingLockoutSeconds;
  final bool showHint;
  final String? errorMessage;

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
    state = const AsyncLoading();
    final current = await AsyncValue.guard(() => _service.verifyPin(pin));

    if (current.hasError) {
      state = AsyncError(current.error!, current.stackTrace!);
      return false;
    }

    final result = current.value!;
    switch (result) {
      case PinVerifySuccess():
        state = const AsyncData(AuthState(status: AuthStatus.authenticated));
        return true;

      case PinVerifyIncorrect(:final failedAttempts, :final showHint):
        state = AsyncData(AuthState(
          status: AuthStatus.unauthenticated,
          failedAttempts: failedAttempts,
          showHint: showHint,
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

  /// Complete initial PIN setup.
  Future<void> setupPin({required String pin, required String hint}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _service.setupPin(pin: pin, hint: hint);
      return const AuthState(status: AuthStatus.authenticated);
    });
  }

  /// Change the existing PIN after verifying the current one.
  Future<bool> changePin({
    required String currentPin,
    required String newPin,
    String? newHint,
  }) async {
    state = const AsyncLoading();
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
  }

  /// Retrieve the stored hint text.
  Future<String?> getPinHint() => _service.getPinHint();
}

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);


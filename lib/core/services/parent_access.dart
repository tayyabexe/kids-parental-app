import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/parent_security_service.dart';
import '../../features/auth/presentation/auth_notifier.dart';
import '../native/native_bridge.dart';
import 'models/session_state.dart';
import 'providers.dart';

/// Whether the parent area is unlocked right now.
@immutable
class ParentSession {
  const ParentSession({required this.unlocked, this.unlockedAt});
  static const ParentSession locked = ParentSession(unlocked: false);
  final bool unlocked;
  final DateTime? unlockedAt;
}

/// Parent-area unlock state, used by the router's `requireParent` guard.
///
/// * `unlock()` is called by `AuthNotifier` after a correct PIN (or a new PIN
///   at setup). Screens normally do not call it.
/// * Locks automatically when the app has been in the background longer than
///   [backgroundTimeout], and when a Kids Mode session starts.
class ParentSessionNotifier extends Notifier<ParentSession>
    with WidgetsBindingObserver {
  static const Duration backgroundTimeout = Duration(minutes: 5);

  DateTime? _backgroundedAt;
  final Stopwatch _background = Stopwatch();

  @override
  ParentSession build() {
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    // Lock only when a session *starts* (transition into SessionActive),
    // not on every 1s tick, so a parent who just entered the PIN on the
    // kids exit screen is not asked for it again.
    ref.listen<AsyncValue<SessionState>>(sessionStateProvider, (prev, next) {
      final wasActive = prev?.valueOrNull is SessionActive;
      if (!wasActive && next.valueOrNull is SessionActive) lock();
    });
    return ParentSession.locked;
  }

  void unlock() =>
      state = ParentSession(unlocked: true, unlockedAt: DateTime.now());

  void lock() {
    if (state.unlocked) state = ParentSession.locked;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        if (_backgroundedAt == null) {
          _backgroundedAt = DateTime.now();
          _background
            ..reset()
            ..start();
        }
      case AppLifecycleState.resumed:
        if (_backgroundedAt != null &&
            _background.elapsed >= backgroundTimeout) {
          lock();
        }
        _backgroundedAt = null;
        _background.stop();
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }
}

final parentSessionProvider =
    NotifierProvider<ParentSessionNotifier, ParentSession>(
        ParentSessionNotifier.new);

/// `true` while the parent area is unlocked. Router guard:
/// `if (!ref.read(parentUnlockedProvider)) return '/pin?from=...'`.
final parentUnlockedProvider =
    Provider<bool>((ref) => ref.watch(parentSessionProvider).unlocked);

/// Onboarding-complete flag (stored with the PIN in secure storage).
class OnboardingNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() =>
      ref.read(parentSecurityServiceProvider).isOnboardingComplete();

  Future<void> complete() async {
    await ref.read(parentSecurityServiceProvider).setOnboardingComplete();
    state = const AsyncData(true);
  }
}

final onboardingCompleteProvider =
    AsyncNotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

/// Where the app should start / be redirected to.
enum AppEntry {
  /// First launch: show onboarding (Theme B).
  onboarding,

  /// Onboarding done but no PIN yet (AUTH-01): PIN setup is mandatory.
  pinSetup,

  /// A Kids Mode session is running: kids area only.
  kidsMode,

  /// Session time is over: "Screen Time Over" screen, PIN to continue.
  sessionExpired,

  /// Normal: welcome / parent area (parent routes still need the PIN).
  home,
}

/// Combines onboarding, PIN and session state. Router `redirect` should
/// watch this and send the user to the matching area. `AsyncLoading` while
/// secure storage and the persisted session are read (show the splash).
final appEntryProvider = Provider<AsyncValue<AppEntry>>((ref) {
  final onboarding = ref.watch(onboardingCompleteProvider);
  final auth = ref.watch(authNotifierProvider);
  final session = ref.watch(sessionStateProvider);

  if (onboarding.isLoading || session.isLoading) {
    return const AsyncLoading();
  }
  final s = session.valueOrNull;
  if (s is SessionActive) return const AsyncData(AppEntry.kidsMode);
  if (s is SessionExpired) return const AsyncData(AppEntry.sessionExpired);
  if (onboarding.valueOrNull != true) {
    return const AsyncData(AppEntry.onboarding);
  }
  // Use the last known auth value so a PIN check in progress does not
  // bounce the router to a splash.
  final status = auth.valueOrNull?.status;
  if (status == null) return const AsyncLoading();
  if (status == AuthStatus.unconfigured) {
    return const AsyncData(AppEntry.pinSetup);
  }
  return const AsyncData(AppEntry.home);
});

/// Monotonic clock for the PIN cooldown, backed by the native bridge.
class NativeSecurityClock implements SecurityClock {
  NativeSecurityClock(this._bridge);
  final NativeBridge _bridge;
  @override
  DateTime now() => DateTime.now();
  @override
  Future<int?> elapsedRealtimeMs() => _bridge.elapsedRealtimeMs();
  @override
  Future<int?> bootCount() => _bridge.bootCount();
}

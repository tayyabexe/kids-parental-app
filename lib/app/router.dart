import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../features/add_video/presentation/add_video_screen.dart';
import '../features/auth/presentation/screens/pin_change_screen.dart';
import '../features/auth/presentation/screens/pin_gate_screen.dart';
import '../features/auth/presentation/screens/pin_setup_screen.dart';
import '../features/categories/presentation/categories_screen.dart';
import '../features/dashboard/presentation/parent_dashboard_screen.dart';
import '../features/downloads/presentation/downloads_screen.dart';
import '../features/gallery/presentation/component_gallery_screen.dart';
import '../features/home/presentation/splash_screen.dart';
import '../features/home/presentation/welcome_screen.dart';
import '../features/kids/presentation/kids_category_screen.dart';
import '../features/kids/presentation/kids_exit_screen.dart';
import '../features/kids/presentation/kids_home_screen.dart';
import '../features/kids/presentation/time_over_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/library/presentation/video_detail_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/parent/presentation/parent_shell.dart';
import '../features/player/presentation/player_screen.dart';
import '../features/premium/presentation/paywall_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/session/presentation/session_setup_screen.dart';
import '../features/settings/presentation/privacy_screen.dart';
import '../features/settings/presentation/profiles_screen.dart';
import '../features/settings/presentation/schedule_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import 'routes.dart';
import 'transitions.dart';

/// Pure redirect logic (unit-tested in test/app/router_redirect_test.dart).
String? resolveRedirect({
  required AsyncValue<AppEntry> entry,
  required bool parentUnlocked,
  required Uri uri,
}) {
  final loc = uri.path;
  if (entry.isLoading || !entry.hasValue) {
    return loc == Routes.splash ? null : Routes.splash;
  }
  switch (entry.requireValue) {
    case AppEntry.onboarding:
      return loc == Routes.onboarding ? null : Routes.onboarding;
    case AppEntry.pinSetup:
      return loc == Routes.pinSetup ? null : Routes.pinSetup;
    case AppEntry.kidsMode:
      final inKids = loc.startsWith(Routes.kids) && loc != Routes.timeOver;
      return inKids ? null : Routes.kids;
    case AppEntry.sessionExpired:
      return loc == Routes.timeOver || loc == Routes.kidsExit
          ? null
          : Routes.timeOver;
    case AppEntry.home:
      if (loc.startsWith(Routes.parent)) {
        if (!parentUnlocked) {
          return '${Routes.pinGate}?next=${Uri.encodeComponent(uri.toString())}';
        }
        return null;
      }
      if (loc == Routes.pinGate) {
        if (parentUnlocked) {
          final next = uri.queryParameters['next'];
          return next != null && next.startsWith(Routes.parent)
              ? next
              : Routes.parent;
        }
        return null;
      }
      if (loc == Routes.home) return parentUnlocked ? Routes.parent : null;
      // Splash, onboarding, PIN setup and any kids route are stale here.
      return parentUnlocked ? Routes.parent : Routes.home;
  }
}

/// Fires whenever the inputs of [resolveRedirect] change.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(appEntryProvider, (_, _) => notifyListeners());
    ref.listen(parentUnlockedProvider, (_, _) => notifyListeners());
  }
}

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => resolveRedirect(
      entry: ref.read(appEntryProvider),
      parentUnlocked: ref.read(parentUnlockedProvider),
      uri: state.uri,
    ),
    routes: [
      GoRoute(
        path: Routes.splash,
        pageBuilder: (c, s) => hubPage(s, const SplashScreen()),
      ),
      GoRoute(
        path: Routes.onboarding,
        pageBuilder: (c, s) => hubPage(s, const OnboardingScreen()),
      ),
      GoRoute(
        path: Routes.pinSetup,
        pageBuilder: (c, s) => hubPage(s, const PinSetupScreen()),
      ),
      GoRoute(
        path: Routes.pinGate,
        pageBuilder: (c, s) =>
            hubPage(s, PinGateScreen(next: s.uri.queryParameters['next'])),
      ),
      GoRoute(
        path: Routes.home,
        pageBuilder: (c, s) => hubPage(s, const WelcomeScreen()),
      ),

      // Parent area (Theme A), behind the PIN gate.
      ShellRoute(
        pageBuilder: (c, s, child) =>
            hubPage(s, ParentShell(location: s.uri.path, child: child)),
        routes: [
          GoRoute(
            path: Routes.parent,
            pageBuilder: (c, s) => NoTransitionPage(
              key: s.pageKey,
              child: const ParentDashboardScreen(),
            ),
          ),
          GoRoute(
            path: Routes.library,
            pageBuilder: (c, s) =>
                NoTransitionPage(key: s.pageKey, child: const LibraryScreen()),
          ),
          GoRoute(
            path: Routes.downloads,
            pageBuilder: (c, s) => NoTransitionPage(
              key: s.pageKey,
              child: const DownloadsScreen(),
            ),
          ),
          GoRoute(
            path: Routes.settings,
            pageBuilder: (c, s) =>
                NoTransitionPage(key: s.pageKey, child: const SettingsScreen()),
          ),
        ],
      ),
      GoRoute(
        path: '${Routes.library}/:id',
        pageBuilder: (c, s) =>
            hubPage(s, VideoDetailScreen(videoId: s.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.addVideo,
        pageBuilder: (c, s) => hubPage(s, const AddVideoScreen()),
      ),
      GoRoute(
        path: Routes.categories,
        pageBuilder: (c, s) => hubPage(s, const CategoriesScreen()),
      ),
      GoRoute(
        path: Routes.session,
        pageBuilder: (c, s) => hubPage(s, const SessionSetupScreen()),
      ),
      GoRoute(
        path: Routes.changePin,
        pageBuilder: (c, s) => hubPage(s, const PinChangeScreen()),
      ),
      GoRoute(
        path: Routes.profiles,
        pageBuilder: (c, s) => hubPage(s, const ProfilesScreen()),
      ),
      GoRoute(
        path: Routes.schedule,
        pageBuilder: (c, s) => hubPage(s, const ScheduleScreen()),
      ),
      GoRoute(
        path: Routes.privacy,
        pageBuilder: (c, s) => hubPage(s, const PrivacyScreen()),
      ),
      GoRoute(
        path: Routes.reports,
        pageBuilder: (c, s) => hubPage(s, const ReportsScreen()),
      ),
      GoRoute(
        path: Routes.paywall,
        pageBuilder: (c, s) => hubPage(s, const PaywallScreen()),
      ),
      GoRoute(
        path: Routes.gallery,
        pageBuilder: (c, s) =>
            hubPage(s, ComponentGalleryScreen(onClose: () => c.pop())),
      ),

      // Kids area (Theme C): the only routes reachable in a session.
      GoRoute(
        path: Routes.kids,
        pageBuilder: (c, s) => hubPage(s, const KidsHomeScreen()),
      ),
      GoRoute(
        path: '/kids/category/:id',
        pageBuilder: (c, s) =>
            hubPage(s, KidsCategoryScreen(categoryId: s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/kids/play/:id',
        pageBuilder: (c, s) =>
            hubPage(s, PlayerScreen(videoId: s.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.timeOver,
        pageBuilder: (c, s) => hubPage(s, const TimeOverScreen()),
      ),
      GoRoute(
        path: Routes.kidsExit,
        pageBuilder: (c, s) => hubPage(s, const KidsExitScreen()),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

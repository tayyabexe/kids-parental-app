// Renders every screen with fake services. With
// `--dart-define=SCREENSHOTS=true` each one is written to docs/screenshots/.
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/features/add_video/presentation/add_video_screen.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/screens/pin_change_screen.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/screens/pin_gate_screen.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/screens/pin_setup_screen.dart';
import 'package:kids_cartoon_hub/features/categories/presentation/categories_screen.dart';
import 'package:kids_cartoon_hub/features/dashboard/presentation/parent_dashboard_screen.dart';
import 'package:kids_cartoon_hub/features/downloads/presentation/downloads_screen.dart';
import 'package:kids_cartoon_hub/features/home/presentation/splash_screen.dart';
import 'package:kids_cartoon_hub/features/home/presentation/welcome_screen.dart';
import 'package:kids_cartoon_hub/features/kids/presentation/kids_category_screen.dart';
import 'package:kids_cartoon_hub/features/kids/presentation/kids_exit_screen.dart';
import 'package:kids_cartoon_hub/features/kids/presentation/kids_home_screen.dart';
import 'package:kids_cartoon_hub/features/kids/presentation/time_over_screen.dart';
import 'package:kids_cartoon_hub/features/library/presentation/library_screen.dart';
import 'package:kids_cartoon_hub/features/library/presentation/video_detail_screen.dart';
import 'package:kids_cartoon_hub/features/onboarding/presentation/onboarding_screen.dart';
import 'package:kids_cartoon_hub/features/parent/presentation/parent_shell.dart';
import 'package:kids_cartoon_hub/features/player/presentation/player_screen.dart';
import 'package:kids_cartoon_hub/features/premium/presentation/paywall_screen.dart';
import 'package:kids_cartoon_hub/features/reports/presentation/reports_screen.dart';
import 'package:kids_cartoon_hub/features/session/presentation/session_setup_screen.dart';
import 'package:kids_cartoon_hub/features/settings/presentation/privacy_screen.dart';
import 'package:kids_cartoon_hub/features/settings/presentation/profiles_screen.dart';
import 'package:kids_cartoon_hub/features/settings/presentation/schedule_screen.dart';
import 'package:kids_cartoon_hub/features/settings/presentation/settings_screen.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../harness.dart';
import '../screen_harness.dart';

Widget shell(String path, Widget child) =>
    ParentShell(location: path, child: child);

Future<void> startSession(dynamic c, {int minutes = 30}) async {
  await c
      .read(sessionServiceProvider)
      .start(
        SessionConfig(
          duration: Duration(minutes: minutes),
          maxVolumePercent: 50,
        ),
      );
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget screen, {
    bool seeded = true,
    bool premium = false,
    Size size = kPhoneSize,
    double textScale = 1,
    bool withPin = false,
    Future<void> Function(dynamic c, dynamic b)? setup,
    Future<void> Function(WidgetTester t)? act,
    void Function()? verify,
  }) async {
    final env = await pumpScreen(
      tester,
      screen,
      seeded: seeded,
      premium: premium,
      size: size,
      textScale: textScale,
      storage: withPin ? await storageWithPin() : null,
      setup: setup == null ? null : (c, b) => setup(c, b),
    );
    if (act != null) await act(tester);
    expect(tester.takeException(), isNull, reason: '$name threw');
    verify?.call();
    await captureScreenshot(tester, name);
    await finish(tester, env);
  }

  group('Theme B', () {
    testWidgets('splash', (t) => shot(t, 'b0_splash', const SplashScreen()));
    testWidgets(
      'onboarding',
      (t) => shot(
        t,
        'b1_onboarding',
        const OnboardingScreen(),
        verify: () => expect(find.text('Continue'), findsOneWidget),
      ),
    );
    testWidgets(
      'onboarding YouTube page',
      (t) => shot(
        t,
        'b1c_onboarding_youtube',
        const OnboardingScreen(),
        act: (t) async {
          for (var i = 0; i < 2; i++) {
            await t.tap(find.byKey(const Key('onboarding-next')));
            await t.pump();
            await t.pump(const Duration(seconds: 1));
          }
          await t.pump(const Duration(milliseconds: 300));
        },
        verify: () => expect(find.text('Set up parent PIN'), findsOneWidget),
      ),
    );
    testWidgets(
      'PIN setup',
      (t) => shot(
        t,
        'b2_pin_setup',
        const PinSetupScreen(),
        act: (t) async {
          await t.tap(find.text('1'));
          await t.tap(find.text('2'));
          await t.pump();
        },
      ),
    );
    testWidgets(
      'PIN gate',
      (t) => shot(t, 'b3_pin_gate', const PinGateScreen(), withPin: true),
    );
    testWidgets(
      'welcome',
      (t) => shot(t, 'b4_welcome', const WelcomeScreen(), withPin: true),
    );
    testWidgets(
      'paywall',
      (t) => shot(
        t,
        'b5_paywall',
        const PaywallScreen(),
        size: const Size(412, 1500),
      ),
    );
    testWidgets(
      'paywall store unavailable',
      (t) => shot(
        t,
        'b5b_paywall_unavailable',
        const PaywallScreen(),
        size: const Size(412, 1200),
        setup: (c, b) async => b.storeAvailable = false,
      ),
    );
    testWidgets(
      'paywall premium active',
      (t) =>
          shot(t, 'b5c_paywall_active', const PaywallScreen(), premium: true),
    );
    testWidgets(
      'change PIN',
      (t) => shot(t, 'b6_change_pin', const PinChangeScreen(), withPin: true),
    );
    testWidgets(
      'kids exit',
      (t) => shot(
        t,
        'b7_kids_exit',
        const KidsExitScreen(),
        withPin: true,
        setup: (c, b) => startSession(c),
      ),
    );
  });

  group('Theme A', () {
    testWidgets(
      'dashboard',
      (t) => shot(
        t,
        'a1_dashboard',
        shell('/parent', const ParentDashboardScreen()),
        size: const Size(412, 1700),
      ),
    );
    testWidgets(
      'dashboard fold',
      (t) => shot(
        t,
        'a1b_dashboard_fold',
        shell('/parent', const ParentDashboardScreen()),
      ),
    );
    testWidgets(
      'library',
      (t) => shot(
        t,
        'a2_library',
        shell('/parent/library', const LibraryScreen()),
      ),
    );
    testWidgets(
      'library empty',
      (t) => shot(
        t,
        'a2b_library_empty',
        shell('/parent/library', const LibraryScreen()),
        seeded: false,
      ),
    );
    testWidgets(
      'add video with result',
      (t) => shot(
        t,
        'a3_add_video',
        const AddVideoScreen(),
        size: const Size(412, 1400),
        act: (t) async {
          await t.enterText(
            find.byKey(const Key('add-url-field')),
            'https://example.com/ocean.mp4',
          );
          await t.pump();
          await t.tap(find.byKey(const Key('add-check')));
          await t.pump(const Duration(milliseconds: 600));
        },
        verify: () =>
            expect(find.byKey(const Key('add-result-media')), findsOneWidget),
      ),
    );
    testWidgets(
      'add video YouTube',
      (t) => shot(
        t,
        'a3b_add_video_youtube',
        const AddVideoScreen(),
        size: const Size(412, 1200),
        act: (t) async {
          await t.enterText(
            find.byKey(const Key('add-url-field')),
            'https://youtu.be/abc123',
          );
          await t.pump();
          await t.tap(find.byKey(const Key('add-check')));
          await t.pump(const Duration(milliseconds: 600));
        },
        verify: () =>
            expect(find.byKey(const Key('add-result-youtube')), findsOneWidget),
      ),
    );
    testWidgets(
      'downloads',
      (t) => shot(
        t,
        'a4_downloads',
        shell('/parent/downloads', const DownloadsScreen()),
        size: const Size(412, 1100),
        setup: (c, b) async {
          final content = c.read(contentServiceProvider);
          for (final u in [
            'https://example.com/farm.mp4',
            'https://example.com/fail-trains.mp4',
          ]) {
            final r = await content.checkUrl(u);
            await content.addFromUrl(r as UrlCheckDirectMedia);
          }
        },
        act: (t) async => t.pump(const Duration(seconds: 2)),
      ),
    );
    testWidgets(
      'video detail',
      (t) => shot(
        t,
        'a5_video_detail',
        const VideoDetailScreen(videoId: 'demo_1'),
        size: const Size(412, 1700),
      ),
    );
    testWidgets(
      'categories',
      (t) => shot(t, 'a6_categories', const CategoriesScreen()),
    );
    testWidgets(
      'session setup',
      (t) => shot(
        t,
        'a7_session_setup',
        const SessionSetupScreen(),
        size: const Size(412, 1700),
      ),
    );
    testWidgets(
      'settings',
      (t) => shot(
        t,
        'a8_settings',
        shell('/parent/settings', const SettingsScreen()),
        size: const Size(412, 1600),
      ),
    );
    testWidgets(
      'reports premium',
      (t) => shot(
        t,
        'a9_reports',
        const ReportsScreen(),
        premium: true,
        size: const Size(412, 1400),
      ),
    );
    testWidgets(
      'reports free upsell',
      (t) => shot(t, 'a9b_reports_upsell', const ReportsScreen()),
    );
    testWidgets(
      'profiles',
      (t) => shot(t, 'a10_profiles', const ProfilesScreen(), premium: true),
    );
    testWidgets(
      'schedule',
      (t) => shot(t, 'a11_schedule', const ScheduleScreen(), premium: true),
    );
    testWidgets(
      'privacy',
      (t) => shot(
        t,
        'a12_privacy',
        const PrivacyScreen(),
        size: const Size(412, 1300),
      ),
    );
  });

  group('Theme C', () {
    testWidgets(
      'kids home',
      (t) => shot(
        t,
        'c1_kids_home',
        const KidsHomeScreen(),
        size: const Size(412, 1500),
        setup: (c, b) => startSession(c),
        verify: () =>
            expect(find.byKey(const Key('kids-hero')), findsOneWidget),
      ),
    );
    testWidgets(
      'kids home fold',
      (t) => shot(
        t,
        'c1b_kids_home_fold',
        const KidsHomeScreen(),
        setup: (c, b) => startSession(c),
      ),
    );
    testWidgets(
      'kids home empty',
      (t) => shot(t, 'c1c_kids_empty', const KidsHomeScreen(), seeded: false),
    );
    testWidgets(
      'kids category',
      (t) => shot(
        t,
        'c2_kids_category',
        const KidsCategoryScreen(categoryId: 'educational'),
        setup: (c, b) => startSession(c),
      ),
    );
    testWidgets(
      'player',
      (t) => shot(
        t,
        'c3_player',
        const PlayerScreen(videoId: 'demo_1'),
        size: kPhoneLandscape,
        setup: (c, b) => startSession(c),
        act: (t) async => t.pump(const Duration(milliseconds: 300)),
      ),
    );
    testWidgets(
      'time over',
      (t) => shot(t, 'c4_time_over', const TimeOverScreen()),
    );
    testWidgets(
      'sleep time',
      (t) => shot(
        t,
        'c5_sleep_time',
        const TimeOverScreen(),
        setup: (c, b) async {
          b.session.value = const SessionExpired(
            reason: SessionExpiredReason.outsideSchedule,
            total: Duration(minutes: 30),
            profileId: 'default',
          );
        },
      ),
    );
  });

  group('200% text', () {
    testWidgets(
      'dashboard',
      (t) => shot(
        t,
        'x1_dashboard_200',
        shell('/parent', const ParentDashboardScreen()),
        textScale: 2,
        size: const Size(412, 2400),
      ),
    );
    testWidgets(
      'pin gate',
      (t) => shot(
        t,
        'x2_pin_gate_200',
        const PinGateScreen(),
        textScale: 2,
        withPin: true,
        size: const Size(412, 1300),
      ),
    );
    testWidgets(
      'kids home',
      (t) => shot(
        t,
        'x3_kids_home_200',
        const KidsHomeScreen(),
        textScale: 2,
        setup: (c, b) => startSession(c),
      ),
    );
    testWidgets(
      'paywall',
      (t) => shot(
        t,
        'x4_paywall_200',
        const PaywallScreen(),
        textScale: 2,
        size: const Size(412, 2600),
      ),
    );
    testWidgets(
      'add video',
      (t) => shot(
        t,
        'x5_add_video_200',
        const AddVideoScreen(),
        textScale: 2,
        size: const Size(412, 1800),
      ),
    );
    testWidgets(
      'session setup',
      (t) => shot(
        t,
        'x6_session_200',
        const SessionSetupScreen(),
        textScale: 2,
        size: const Size(412, 3200),
      ),
    );
  });
}

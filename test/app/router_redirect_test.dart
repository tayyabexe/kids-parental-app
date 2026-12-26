import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/app/router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';

String? go(AppEntry? entry, String location, {bool unlocked = false}) =>
    resolveRedirect(
      entry: entry == null ? const AsyncLoading() : AsyncData(entry),
      parentUnlocked: unlocked,
      uri: Uri.parse(location),
    );

void main() {
  test('loading shows the splash', () {
    expect(go(null, Routes.parent), Routes.splash);
    expect(go(null, Routes.splash), isNull);
  });

  test('first launch: onboarding, then mandatory PIN setup', () {
    expect(go(AppEntry.onboarding, Routes.parent), Routes.onboarding);
    expect(go(AppEntry.onboarding, Routes.kids), Routes.onboarding);
    expect(go(AppEntry.pinSetup, Routes.onboarding), Routes.pinSetup);
    expect(go(AppEntry.pinSetup, Routes.parent), Routes.pinSetup);
  });

  test('parent routes need the PIN', () {
    expect(
      go(AppEntry.home, Routes.library),
      '${Routes.pinGate}?next=${Uri.encodeComponent(Routes.library)}',
    );
    expect(go(AppEntry.home, Routes.library, unlocked: true), isNull);
    expect(
      go(
        AppEntry.home,
        '${Routes.pinGate}?next=%2Fparent%2Fdownloads',
        unlocked: true,
      ),
      Routes.downloads,
    );
    expect(go(AppEntry.home, Routes.pinSetup, unlocked: true), Routes.parent);
    expect(go(AppEntry.home, Routes.home), isNull);
    expect(go(AppEntry.home, Routes.kids), Routes.home);
  });

  test('a running session keeps everyone in the kids area', () {
    expect(go(AppEntry.kidsMode, Routes.parent, unlocked: true), Routes.kids);
    expect(go(AppEntry.kidsMode, Routes.paywall, unlocked: true), Routes.kids);
    expect(go(AppEntry.kidsMode, Routes.home), Routes.kids);
    expect(go(AppEntry.kidsMode, Routes.play('v1')), isNull);
    expect(go(AppEntry.kidsMode, Routes.kidsExit), isNull);
  });

  test('time over allows only the lock screen and the PIN exit', () {
    expect(go(AppEntry.sessionExpired, Routes.kids), Routes.timeOver);
    expect(go(AppEntry.sessionExpired, Routes.play('v1')), Routes.timeOver);
    expect(
      go(AppEntry.sessionExpired, Routes.parent, unlocked: true),
      Routes.timeOver,
    );
    expect(go(AppEntry.sessionExpired, Routes.kidsExit), isNull);
  });
}

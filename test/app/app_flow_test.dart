// End-to-end UI flow through the real router with Core's fakes:
// onboarding -> PIN setup -> dashboard -> session -> kids -> parent exit.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_backend.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_overrides.dart';
import 'package:kids_cartoon_hub/main.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../ui/harness.dart';

Future<void> settle(WidgetTester t, [int frames = 8]) async {
  for (var i = 0; i < frames; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Future<void> typePin(WidgetTester t, String pin) async {
  for (final d in pin.split('')) {
    await t.tap(find.text(d));
    await t.pump();
  }
  await t.tap(find.bySemanticsLabel('Confirm'));
  await settle(t, 4);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('parent sets up, starts Kids Mode, child browses, parent exits', (
    t,
  ) async {
    setPhoneSize(t);
    final backend = FakeBackend.seeded();
    await t.pumpWidget(
      ProviderScope(
        overrides: fakeServiceOverrides(backend: backend),
        child: const KidsCartoonHubApp(),
      ),
    );
    await settle(t);

    // Onboarding (Theme B).
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(const Key('onboarding-next')));
      await settle(t);
    }

    // PIN setup.
    expect(
      find.textContaining('parent PIN', findRichText: true),
      findsOneWidget,
    );
    await typePin(t, '1357');
    await typePin(t, '1357');
    await t.tap(find.text('Finish setup'));
    await settle(t);

    // Dashboard (Theme A).
    expect(find.text('Dashboard'), findsOneWidget);
    await t.tap(find.byKey(const Key('dashboard-start-kids')));
    await settle(t);
    expect(find.text('Kids Mode'), findsWidgets);
    await t.tap(find.byKey(const Key('session-start')));
    await settle(t);

    // Kids home (Theme C), no grown-up controls except the discreet lock.
    expect(find.byKey(const Key('kids-hero')), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
    expect(find.textContaining('\$'), findsNothing);

    // Parent exit: long-press, PIN, end.
    await t.longPress(find.byKey(const Key('kids-parent-exit')));
    await settle(t);
    await typePin(t, '1357');
    expect(find.byKey(const Key('exit-end-session')), findsOneWidget);
    await t.tap(find.byKey(const Key('exit-end-session')));
    await settle(t, 12);
    expect(find.byKey(const Key('kids-hero')), findsNothing);

    backend.dispose();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}

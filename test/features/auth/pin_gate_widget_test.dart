import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_overrides.dart';
import 'package:kids_cartoon_hub/core/services/fakes/in_memory_secure_storage.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/screens/pin_gate_screen.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/screens/pin_setup_screen.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/widgets/masked_keypad.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../ui/screen_harness.dart';

Widget _glow(Widget child) => MaterialApp(
      home: HubThemeScope(variant: HubVariant.glow, child: Scaffold(body: child)),
    );

Future<void> _type(WidgetTester tester, String digits, {bool confirm = true}) async {
  for (final d in digits.split('')) {
    await tester.tap(find.text(d));
    await tester.pump();
  }
  if (confirm && digits.length < 6) {
    await tester.tap(find.bySemanticsLabel('Confirm'));
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  group('MaskedKeypad (Theme B)', () {
    testWidgets('renders all digits, clear and delete', (tester) async {
      await tester.pumpWidget(_glow(MaskedKeypad(onKeyTap: (_) {})));
      for (final d in ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9']) {
        expect(find.text(d), findsOneWidget);
      }
      expect(find.text('CLR'), findsOneWidget);
      expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);
    });

    testWidgets('fires key values and respects enabled', (tester) async {
      final keys = <String>[];
      await tester.pumpWidget(_glow(MaskedKeypad(onKeyTap: keys.add)));
      await tester.tap(find.text('7'));
      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.tap(find.text('CLR'));
      expect(keys, ['7', 'backspace', 'clear']);

      keys.clear();
      await tester.pumpWidget(_glow(MaskedKeypad(onKeyTap: keys.add, enabled: false)));
      await tester.tap(find.text('5'));
      expect(keys, isEmpty);
    });

    testWidgets('keys are at least 56dp', (tester) async {
      await tester.pumpWidget(_glow(MaskedKeypad(onKeyTap: (_) {})));
      for (final d in ['1', '5', '9', '0']) {
        RenderObject? r = tester.element(find.text(d)).renderObject;
        var ok = false;
        while (r != null) {
          if (r is RenderBox && r.size.height >= 56) {
            ok = true;
            break;
          }
          r = r.parent;
        }
        expect(ok, isTrue, reason: 'key $d');
      }
    });
  });

  group('PinSetupScreen', () {
    testWidgets('create, confirm, finish stores the PIN (AUTH-01/02)', (tester) async {
      var done = false;
      final storage = InMemorySecureStorage();
      final env = await pumpScreen(tester, PinSetupScreen(onSetupComplete: () => done = true),
          storage: storage, seeded: false);
      expect(find.textContaining('parent PIN', findRichText: true), findsOneWidget);
      await _type(tester, '2468');
      expect(find.textContaining('once more', findRichText: true), findsOneWidget);
      await _type(tester, '2468');
      expect(find.text('Finish setup'), findsOneWidget);
      await tester.tap(find.text('Finish setup'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(done, isTrue);
      expect(env.read(authNotifierProvider).valueOrNull?.status, AuthStatus.authenticated);
      final stored = await tester.runAsync(() => storage.readAll());
      expect(stored!.values.any((v) => v.contains('2468')), isFalse, reason: 'PIN must never be stored in plain text');
      await finish(tester, env);
    });

    testWidgets('mismatch returns to step 1 with a message', (tester) async {
      final env = await pumpScreen(tester, const PinSetupScreen(), seeded: false);
      await _type(tester, '1234');
      await _type(tester, '5678');
      expect(find.textContaining('did not match'), findsOneWidget);
      expect(find.textContaining('parent PIN', findRichText: true), findsOneWidget);
      await finish(tester, env);
    });

    testWidgets('six digits submit without the confirm key', (tester) async {
      final env = await pumpScreen(tester, const PinSetupScreen(), seeded: false);
      await _type(tester, '123456', confirm: false);
      expect(find.textContaining('once more', findRichText: true), findsOneWidget);
      await finish(tester, env);
    });
  });

  group('PinGateScreen (AUTH-03/04)', () {
    testWidgets('wrong PIN shows an error; right PIN unlocks', (tester) async {
      final env = await pumpScreen(tester, const PinGateScreen(), storage: await storageWithPin());
      await _type(tester, '9999');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      expect(find.textContaining('Wrong PIN'), findsOneWidget);
      await _type(tester, '1234');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      expect(env.read(parentUnlockedProvider), isTrue);
      await finish(tester, env);
    });

    testWidgets('five wrong tries lock the keypad with a countdown', (tester) async {
      final env = await pumpScreen(tester, const PinGateScreen(), storage: await storageWithPin());
      for (var i = 0; i < 5; i++) {
        await _type(tester, '0000');
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      expect(find.textContaining('Too many tries'), findsOneWidget);
      await finish(tester, env);
    });
  });
}

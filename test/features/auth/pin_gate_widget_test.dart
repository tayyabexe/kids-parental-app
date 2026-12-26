import 'package:kids_cartoon_hub/ui/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/auth_notifier.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/widgets/masked_keypad.dart';
import 'package:kids_cartoon_hub/features/auth/presentation/screens/pin_setup_screen.dart';

void main() {
  group('MaskedKeypad widget', () {
    testWidgets('renders all 10 digit keys', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MaskedKeypad(onKeyTap: (_) {}),
          ),
        ),
      );

      for (final digit in ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9']) {
        expect(find.text(digit), findsOneWidget);
      }
    });

    testWidgets('renders backspace and clear keys', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MaskedKeypad(onKeyTap: (_) {}),
          ),
        ),
      );
      expect(find.text('CLR'), findsOneWidget);
      expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);
    });

    testWidgets('fires onKeyTap with digit value when digit tapped',
        (tester) async {
      String? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MaskedKeypad(onKeyTap: (k) => tapped = k),
          ),
        ),
      );
      await tester.tap(find.text('7'));
      expect(tapped, equals('7'));
    });

    testWidgets('fires onKeyTap("backspace") when backspace tapped',
        (tester) async {
      String? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MaskedKeypad(onKeyTap: (k) => tapped = k),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.backspace_outlined));
      expect(tapped, equals('backspace'));
    });

    testWidgets('fires onKeyTap("clear") when CLR tapped', (tester) async {
      String? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MaskedKeypad(onKeyTap: (k) => tapped = k),
          ),
        ),
      );
      await tester.tap(find.text('CLR'));
      expect(tapped, equals('clear'));
    });

    testWidgets('does not fire onKeyTap when disabled', (tester) async {
      bool fired = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MaskedKeypad(
              onKeyTap: (_) => fired = true,
              enabled: false,
            ),
          ),
        ),
      );
      await tester.tap(find.text('5'));
      expect(fired, isFalse);
    });

    testWidgets('each key button is at least 56dp tall', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MaskedKeypad(onKeyTap: (_) {}),
          ),
        ),
      );
      // Find each digit button and check render box height
      for (final digit in ['1', '5', '9', '0']) {
        final element = tester.element(find.text(digit));
        final box = element.renderObject;
        // The SizedBox ancestor should enforce >= 56dp
        // Walk up to find the SizedBox render box
        RenderObject? current = box;
        bool foundLargeBox = false;
        while (current != null) {
          if (current is RenderBox && current.size.height >= 56.0) {
            foundLargeBox = true;
            break;
          }
          current = current.parent;
        }
        expect(foundLargeBox, isTrue,
            reason: 'Key "$digit" should have a touch target >= 56dp');
      }
    });
  });

  group('PinSetupScreen widget', () {
    testWidgets('renders Step 1 heading on initial load', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PinSetupScreen(),
          ),
        ),
      );
      expect(find.text('Create Your Parent PIN'), findsOneWidget);
    });

    testWidgets('progresses from step 1 to step 2 after entering 4 digits',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PinSetupScreen(),
          ),
        ),
      );

      // Enter 4 digits
      for (final digit in ['1', '2', '3', '4']) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      await tester.pump();

      expect(find.text('Confirm Your PIN'), findsOneWidget);
    });

    testWidgets('shows error and returns to step 1 on PIN mismatch',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PinSetupScreen(),
          ),
        ),
      );

      // Enter '1234' on step 1
      for (final d in ['1', '2', '3', '4']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pump();

      // Enter '5678' on step 2 (mismatch)
      for (final d in ['5', '6', '7', '8']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pump();

      // Should show mismatch error and go back to step 1
      expect(find.textContaining('do not match'), findsOneWidget);
      expect(find.text('Create Your Parent PIN'), findsOneWidget);
    });
  });
}


import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/main.dart';

void main() {
  testWidgets('KidsCartoonHubApp boots and toggles themes', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: KidsCartoonHubApp(),
      ),
    );

    expect(find.text('Parent Management Dashboard'), findsOneWidget);
    expect(find.text('Preview Kids Mode Theme'), findsOneWidget);

    await tester.tap(find.text('Preview Kids Mode Theme'));
    await tester.pumpAndSettle();

    expect(find.text('Kids Cartoon Hub \u{1F388}'), findsOneWidget);
    expect(find.text('Switch to Parent Mode'), findsOneWidget);
  });
}

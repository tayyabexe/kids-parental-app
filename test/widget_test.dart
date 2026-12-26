import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_backend.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_overrides.dart';
import 'package:kids_cartoon_hub/main.dart';

void main() {
  testWidgets('first launch opens onboarding', (tester) async {
    final backend = FakeBackend();
    await tester.pumpWidget(ProviderScope(
      overrides: fakeServiceOverrides(backend: backend),
      child: const KidsCartoonHubApp(),
    ));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Set up parent PIN'), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
    backend.dispose();
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/main.dart';

void main() {
  testWidgets('KidsCartoonHubApp boots', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KidsCartoonHubApp()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/features/gallery/presentation/component_gallery_screen.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'harness.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final v in HubVariant.values) {
    testWidgets('component gallery renders in ${v.name} theme', (tester) async {
      setPhoneSize(tester, size: const Size(412, 2600));
      await tester.pumpWidget(
        screenshotFrame(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: ComponentGalleryScreen(initial: v, onClose: () {}),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.text('Components'), findsOneWidget);
      await captureScreenshot(tester, 'gallery_${v.name}');
    });
  }
}

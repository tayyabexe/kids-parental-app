// Shared helpers for widget, golden and screenshot tests.
//
// * Loads the bundled Urbanist / Inter fonts and Material Icons so rendered
//   screenshots show real glyphs instead of boxes.
// * `captureScreenshot` writes a PNG to docs/screenshots/ only when tests run
//   with `--dart-define=SCREENSHOTS=true`, so normal test runs never touch
//   the working tree.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

const bool kWriteScreenshots = bool.fromEnvironment('SCREENSHOTS');
const Size kPhoneSize = Size(412, 915);
const Size kPhoneLandscape = Size(915, 412);
final screenshotBoundaryKey = GlobalKey(debugLabel: 'screenshot-boundary');

bool _fontsLoaded = false;

Future<void> loadAppFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  final urbanist = FontLoader('Urbanist');
  for (final w in [
    '300Light',
    '400Regular',
    '500Medium',
    '600SemiBold',
    '700Bold',
    '800ExtraBold',
  ]) {
    urbanist.addFont(rootBundle.load('assets/fonts/Urbanist_$w.ttf'));
  }
  await urbanist.load();
  final inter = FontLoader('Inter');
  for (final w in ['400Regular', '500Medium', '600SemiBold', '700Bold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter_$w.ttf'));
  }
  await inter.load();

  // Material Icons: from the test asset bundle, else from the Flutter SDK.
  ByteData? icons;
  try {
    icons = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
  } catch (_) {
    final root =
        Platform.environment['FLUTTER_ROOT'] ??
        File(
          Platform.resolvedExecutable,
        ).parent.parent.parent.parent.parent.parent.path;
    final f = File(
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (f.existsSync()) icons = ByteData.sublistView(f.readAsBytesSync());
  }
  if (icons != null) {
    final loader = FontLoader('MaterialIcons')..addFont(Future.value(icons));
    await loader.load();
  }
}

/// Sets a phone-sized surface for the test.
void setPhoneSize(WidgetTester tester, {Size size = kPhoneSize}) {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

/// Wraps [child] so it can be captured.
Widget screenshotFrame(Widget child) =>
    RepaintBoundary(key: screenshotBoundaryKey, child: child);

/// Writes docs/screenshots/[name].png when SCREENSHOTS=true.
Future<void> captureScreenshot(WidgetTester tester, String name) async {
  if (!kWriteScreenshots) return;
  final boundary =
      screenshotBoundaryKey.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('docs/screenshots')..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

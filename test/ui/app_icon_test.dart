// Draws the launcher icon and splash logo from AppMarkPainter. Runs only with
// `--dart-define=ICONS=true`, writing into android/app/src/main/res.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/ui/components/app_mark.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

const bool kWriteIcons = bool.fromEnvironment('ICONS');
const _res = 'android/app/src/main/res';
const _densities = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

Future<void> _render(
  String path,
  int px,
  CustomPainter painter, {
  double inset = 0,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final pad = px * inset;
  canvas.translate(pad, pad);
  painter.paint(canvas, Size.square(px - pad * 2));
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  test('app mark paints without errors', () async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    AppMarkPainter().paint(canvas, const Size.square(96));
    AppMarkPainter(
      background: false,
      scale: 0.6,
    ).paint(canvas, const Size.square(96));
    final image = await recorder.endRecording().toImage(96, 96);
    expect(image.width, 96);
  });

  test('write launcher icons and splash logo', () async {
    if (!kWriteIcons) return;
    for (final e in _densities.entries) {
      final d = e.value;
      // Legacy icon: the full mark with a little breathing room.
      await _render(
        '$_res/mipmap-${e.key}/ic_launcher.png',
        (48 * d).round(),
        AppMarkPainter(),
        inset: 0.04,
      );
      // Adaptive foreground: glyph only, inside the 66dp safe zone of 108dp.
      await _render(
        '$_res/mipmap-${e.key}/ic_launcher_foreground.png',
        (108 * d).round(),
        AppMarkPainter(background: false, scale: 0.62),
      );
      // Splash logo (96dp).
      await _render(
        '$_res/drawable-${e.key}/splash_logo.png',
        (96 * d).round(),
        AppMarkPainter(),
      );
    }
  });
}

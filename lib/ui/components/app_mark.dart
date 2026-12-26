import 'dart:math' as math;

import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// The app's own mark: a rounded square with the poster gradient, a soft
/// play triangle and a small star. Also drawn into the launcher icon.
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Kids Cartoon Hub',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: AppMarkPainter()),
      ),
    );
  }
}

class AppMarkPainter extends CustomPainter {
  AppMarkPainter({this.background = true, this.scale = 1});

  /// Draw the rounded gradient square (false for the adaptive-icon
  /// foreground layer, whose background is drawn by the launcher).
  final bool background;

  /// Scales the play triangle and star around the centre.
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final full = size.shortestSide;
    final rect = Offset.zero & Size.square(full);
    if (background) {
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(full * 0.28));
      _drawBackground(canvas, rect, rrect);
    }
    canvas.save();
    canvas.translate(full * (1 - scale) / 2, full * (1 - scale) / 2);
    final s = full * scale;
    _drawGlyph(canvas, s);
    canvas.restore();
  }

  void _drawBackground(Canvas canvas, Rect rect, RRect rrect) {
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [HubPalette.posterTop, HubPalette.posterBottom],
        ).createShader(rect),
    );
  }

  void _drawGlyph(Canvas canvas, double s) {
    // Soft play triangle with rounded corners.
    final tri = Path()
      ..moveTo(s * 0.38, s * 0.28)
      ..lineTo(s * 0.74, s * 0.5)
      ..lineTo(s * 0.38, s * 0.72)
      ..close();
    canvas.drawPath(
      tri,
      Paint()
        ..color = HubPalette.white
        ..style = PaintingStyle.fill
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      tri,
      Paint()
        ..color = HubPalette.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.08
        ..strokeJoin = StrokeJoin.round,
    );
    // Small yellow star, top-right.
    canvas.drawPath(
      _star(Offset(s * 0.76, s * 0.25), s * 0.1, s * 0.045),
      Paint()..color = HubPalette.posterAccent,
    );
  }

  Path _star(Offset c, double outer, double inner) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outer : inner;
      final a = -1.5707963267948966 + i * 0.6283185307179586;
      final pt = c + Offset(r * math.cos(a), r * math.sin(a));
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    return p..close();
  }

  @override
  bool shouldRepaint(AppMarkPainter oldDelegate) => false;
}

import 'dart:math' as math;

import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Paints the background that belongs to the surrounding theme:
/// flat grey canvas (A), night with one violet glow (B), gradient poster (C).
class HubBackground extends StatelessWidget {
  const HubBackground({super.key, required this.child, this.glowAlignment});

  final Widget child;

  /// Theme B only: where the single glow sits.
  final Alignment? glowAlignment;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    switch (hub.variant) {
      case HubVariant.parent:
        return ColoredBox(color: hub.canvas, child: child);
      case HubVariant.glow:
        return GlowBackground(
          alignment: glowAlignment ?? const Alignment(0.9, 1.05),
          child: child,
        );
      case HubVariant.kids:
        return PosterBackground(child: child);
    }
  }
}

/// Theme B: near-black page with ONE large, static, blurred violet glow.
class GlowBackground extends StatelessWidget {
  const GlowBackground({
    super.key,
    required this.child,
    this.alignment = const Alignment(0.9, 1.05),
  });

  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: HubPalette.night),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: CustomPaint(painter: _GlowPainter(alignment)),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.alignment);
  final Alignment alignment;

  @override
  void paint(Canvas canvas, Size size) {
    final center = alignment.alongSize(size);
    final radius = math.max(size.width, size.height) * 0.62;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          HubPalette.glowLilac.withValues(alpha: 0.85),
          HubPalette.glowViolet.withValues(alpha: 0.75),
          HubPalette.glowViolet.withValues(alpha: 0.28),
          HubPalette.night.withValues(alpha: 0),
        ],
        stops: const [0, 0.22, 0.55, 1],
      ).createShader(rect);
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.alignment != alignment;
}

/// Theme C: soft vertical gradient with a faint white ribbon curve, echoing
/// the poster reference without copying its artwork.
class PosterBackground extends StatelessWidget {
  const PosterBackground({super.key, required this.child, this.ribbon = true});

  final Widget child;
  final bool ribbon;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: hub.canvas,
        gradient: hub.backgroundGradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (ribbon)
            ExcludeSemantics(
              child: CustomPaint(
                painter: _RibbonPainter(
                  hub.ink == HubPalette.white
                      ? HubPalette.white.withValues(alpha: 0.07)
                      : HubPalette.white.withValues(alpha: 0.45),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  _RibbonPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = math.min(w, h) * 0.16;
    final path = Path()
      ..moveTo(-stroke, h * 0.18)
      ..cubicTo(w * 0.35, h * 0.06, w * 0.55, h * 0.42, w * 0.3, h * 0.55)
      ..cubicTo(w * 0.05, h * 0.68, w * 0.6, h * 0.92, w + stroke, h * 0.78);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RibbonPainter old) => old.color != color;
}

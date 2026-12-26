import 'dart:math' as math;

import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'tone.dart';

double _clamp01(double v) => v.isNaN ? 0 : v.clamp(0.0, 1.0);

/// Dashed progress bar (ZTRUCT "structural progress"): [segments] short
/// rounded dashes, the first `value * segments` filled.
class SegmentedBar extends StatelessWidget {
  const SegmentedBar({
    super.key,
    required this.value,
    this.segments = 10,
    this.height = 4,
    this.color,
    this.semanticLabel,
  });

  final double value;
  final int segments;
  final double height;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = BentoToneScope.of(context);
    final filled = (_clamp01(value) * segments).round();
    return Semantics(
      label: semanticLabel,
      value: '${(_clamp01(value) * 100).round()}%',
      child: Row(
        children: List.generate(segments, (i) {
          return Expanded(
            child: Container(
              height: height,
              margin: EdgeInsets.only(right: i == segments - 1 ? 0 : 4),
              decoration: BoxDecoration(
                color: i < filled ? (color ?? c.fill) : c.track,
                borderRadius: BorderRadius.circular(HubRadius.pill),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// One part of a [StackedBar].
class BarPart {
  const BarPart(this.value, this.color, {this.label});
  final double value;
  final Color color;
  final String? label;
}

/// Horizontal stacked bar (storage: videos / other apps / free).
class StackedBar extends StatelessWidget {
  const StackedBar({
    super.key,
    required this.parts,
    required this.total,
    this.height = 12,
    this.semanticLabel,
  });

  final List<BarPart> parts;
  final double total;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = BentoToneScope.of(context);
    return Semantics(
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(HubRadius.pill),
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, box) {
              final children = <Widget>[];
              var used = 0.0;
              for (final p in parts) {
                final f = total <= 0 ? 0.0 : _clamp01(p.value / total);
                used += f;
                children.add(
                  Container(
                    width: box.maxWidth * f,
                    margin: const EdgeInsets.only(right: 2),
                    color: p.color,
                  ),
                );
              }
              return Container(
                color: c.track,
                alignment: Alignment.centerLeft,
                child: used <= 0 ? null : Row(children: children),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Thin progress line: solid filled part, then a dotted remainder
/// (ZTRUCT executive summary bars).
class ThinProgressBar extends StatelessWidget {
  const ThinProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 4,
    this.dotted = true,
    this.semanticLabel,
  });

  final double value;
  final Color? color;
  final double height;
  final bool dotted;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = BentoToneScope.of(context);
    final v = _clamp01(value);
    return Semantics(
      label: semanticLabel,
      value: '${(v * 100).round()}%',
      child: SizedBox(
        height: math.max(height, 6),
        width: double.infinity,
        child: CustomPaint(
          painter: _ThinBarPainter(
            value: v,
            fill: color ?? c.fill,
            track: c.track,
            height: height,
            dotted: dotted,
          ),
        ),
      ),
    );
  }
}

class _ThinBarPainter extends CustomPainter {
  _ThinBarPainter({
    required this.value,
    required this.fill,
    required this.track,
    required this.height,
    required this.dotted,
  });

  final double value;
  final Color fill;
  final Color track;
  final double height;
  final bool dotted;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final fillW = size.width * value;
    final p = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = height;
    if (dotted) {
      p.color = track;
      p.strokeWidth = 2;
      for (var x = fillW + 6; x < size.width; x += 5) {
        canvas.drawLine(
          Offset(x, y - height / 2),
          Offset(x, y + height / 2),
          p,
        );
      }
    } else {
      p.color = track;
      canvas.drawLine(
        Offset(height / 2, y),
        Offset(size.width - height / 2, y),
        p,
      );
    }
    if (fillW > 0) {
      p
        ..color = fill
        ..strokeWidth = height;
      canvas.drawLine(
        Offset(height / 2, y),
        Offset(math.max(height / 2, fillW - height / 2), y),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_ThinBarPainter o) =>
      o.value != value || o.fill != fill || o.track != track;
}

/// Half-circle gauge with a dotted inner ring (ZTRUCT compliance gauge).
/// The last [alertFrom]..1 part of the arc can be drawn in the alert colour.
class HalfGauge extends StatelessWidget {
  const HalfGauge({
    super.key,
    required this.value,
    required this.centerValue,
    this.centerUnit,
    this.caption,
    this.alertFrom,
    this.size = 180,
    this.semanticLabel,
  });

  final double value;
  final String centerValue;
  final String? centerUnit;
  final String? caption;
  final double? alertFrom;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final c = BentoToneScope.of(context);
    final v = _clamp01(value);
    return Semantics(
      label: semanticLabel ?? caption,
      value: '$centerValue${centerUnit ?? ''}',
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size * 0.58,
        child: CustomPaint(
          painter: _GaugePainter(
            value: v,
            fill: c.fill,
            track: c.track,
            alert: hub.alert,
            alertFrom: alertFrom,
          ),
          child: Align(
            alignment: const Alignment(0, 0.95),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: size * 0.16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: centerValue,
                            style: hub.text.metric.copyWith(color: c.fg),
                          ),
                          if (centerUnit != null)
                            TextSpan(
                              text: centerUnit,
                              style: hub.text.label.copyWith(color: c.fgMuted),
                            ),
                        ],
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption!,
                        style: hub.text.micro.copyWith(color: c.fgMuted),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.value,
    required this.fill,
    required this.track,
    required this.alert,
    this.alertFrom,
  });

  final double value;
  final Color fill;
  final Color track;
  final Color alert;
  final double? alertFrom;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.035;
    final r = size.width / 2 - stroke;
    final center = Offset(size.width / 2, size.width / 2);
    final rect = Rect.fromCircle(center: center, radius: r);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(rect, math.pi, math.pi, false, base);

    // Dotted inner ring.
    final dots = Paint()..color = track;
    final innerR = r - stroke * 2.6;
    for (var i = 0; i <= 40; i++) {
      final a = math.pi + math.pi * i / 40;
      canvas.drawCircle(
        center + Offset(math.cos(a) * innerR, math.sin(a) * innerR),
        stroke * 0.22,
        dots..color = (i / 40) <= value ? fill.withValues(alpha: 0.55) : track,
      );
    }

    if (value > 0) {
      final split = alertFrom == null ? value : math.min(value, alertFrom!);
      canvas.drawArc(rect, math.pi, math.pi * split, false, base..color = fill);
      if (alertFrom != null && value > alertFrom!) {
        canvas.drawArc(
          rect,
          math.pi + math.pi * alertFrom!,
          math.pi * (value - alertFrom!),
          false,
          base..color = alert,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GaugePainter o) => o.value != value || o.fill != fill;
}

/// FleetX "health" tick bar: many thin rounded ticks; the last [alertTicks]
/// filled ticks are drawn in the alert colour.
class TickBar extends StatelessWidget {
  const TickBar({
    super.key,
    required this.value,
    this.ticks = 28,
    this.alertTicks = 0,
    this.height = 22,
    this.semanticLabel,
  });

  final double value;
  final int ticks;
  final int alertTicks;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final c = BentoToneScope.of(context);
    final filled = (_clamp01(value) * ticks).round();
    return Semantics(
      label: semanticLabel,
      value: '${(_clamp01(value) * 100).round()}%',
      child: SizedBox(
        height: height,
        child: Row(
          children: List.generate(ticks, (i) {
            final isFilled = i < filled;
            final isAlert = isFilled && i >= filled - alertTicks;
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 1.2),
                decoration: BoxDecoration(
                  color: isAlert
                      ? hub.alert
                      : isFilled
                      ? c.fgMuted.withValues(alpha: 0.55)
                      : c.track,
                  borderRadius: BorderRadius.circular(HubRadius.pill),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// One bar of a [MiniBarChart].
class MiniBar {
  const MiniBar(this.label, this.value, {this.highlight = false});
  final String label;
  final double value;
  final bool highlight;
}

/// Small rounded column chart for reports (one highlighted bar in accent,
/// the rest in the data colour).
class MiniBarChart extends StatelessWidget {
  const MiniBarChart({
    super.key,
    required this.bars,
    this.height = 120,
    this.semanticLabel,
  });

  final List<MiniBar> bars;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final c = BentoToneScope.of(context);
    final maxV = bars.fold<double>(0, (m, b) => math.max(m, b.value));
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final b in bars)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: FractionallySizedBox(
                          heightFactor: maxV <= 0
                              ? 0.04
                              : math.max(0.04, b.value / maxV),
                          child: Center(
                            child: Container(
                              width: 14,
                              decoration: BoxDecoration(
                                color: b.highlight ? hub.accent : hub.data,
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        b.label,
                        maxLines: 1,
                        style: hub.text.micro.copyWith(color: c.fgMuted),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

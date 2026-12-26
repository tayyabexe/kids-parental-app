import 'dart:math' as math;

import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'thumbnail.dart';

/// Icon for a category key; used everywhere a category appears so that
/// non-readers can recognise it by picture.
IconData categoryIcon(String? key) {
  switch ((key ?? '').toLowerCase()) {
    case 'educational':
    case 'learning':
      return Icons.school_rounded;
    case 'animals':
      return Icons.pets_rounded;
    case 'adventure':
      return Icons.explore_rounded;
    case 'comedy':
    case 'funny':
      return Icons.sentiment_very_satisfied_rounded;
    case 'favorites':
    case 'favourites':
      return Icons.favorite_rounded;
    case 'music':
    case 'songs':
      return Icons.music_note_rounded;
    case 'stories':
      return Icons.auto_stories_rounded;
    case 'nature':
      return Icons.park_rounded;
    case 'space':
      return Icons.rocket_launch_rounded;
    case 'vehicles':
      return Icons.directions_car_rounded;
    default:
      return Icons.local_movies_rounded;
  }
}

/// Height of a horizontal row of [KidsCategoryBubble]s (grows with text size).
double kidsBubbleRowHeight(BuildContext context, {double size = 84}) {
  final hub = HubTheme.of(context);
  final line =
      MediaQuery.textScalerOf(context).scale(hub.text.label.fontSize!) * 1.4;
  return size + 6 + line + 6;
}

/// Height of a horizontal row of [KidsVideoCard]s of [width] (grows with
/// text size).
double kidsCardRowHeight(BuildContext context, {double width = 220}) {
  final hub = HubTheme.of(context);
  final line =
      MediaQuery.textScalerOf(context).scale(hub.text.body.fontSize!) * 1.45;
  return width * 11 / 16 + HubSpace.xs + line + 6;
}

/// Big round kids button (player controls, exits). At least 64dp.
class KidsRoundButton extends StatelessWidget {
  const KidsRoundButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.size = HubTouch.kids,
    this.accent = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final double size;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final s = math.max(size, HubTouch.kids);
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: accent ? hub.accent : hub.ink.withValues(alpha: 0.2),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: s,
            height: s,
            child: Icon(
              icon,
              size: s * 0.5,
              color: accent ? hub.onAccent : hub.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Thin rounded progress strip used on kids video cards.
class KidsProgressStrip extends StatelessWidget {
  const KidsProgressStrip({super.key, required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(HubRadius.pill),
      child: SizedBox(
        height: 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: hub.surfaceDark.withValues(alpha: 0.45)),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0.0, 1.0),
              child: ColoredBox(color: hub.accent),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kids video card: big thumbnail, rounded 28+, optional progress strip and
/// favourite heart. One tap plays. The title is short and secondary.
class KidsVideoCard extends StatelessWidget {
  const KidsVideoCard({
    super.key,
    required this.id,
    required this.title,
    required this.onTap,
    this.thumbnailPath,
    this.progress,
    this.favourite = false,
    this.categoryKey,
    this.width = 220,
    this.showTitle = true,
  });

  final String id;
  final String title;
  final VoidCallback onTap;
  final String? thumbnailPath;
  final double? progress;
  final bool favourite;
  final String? categoryKey;
  final double width;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final r = hub.innerRadius;
    return Semantics(
      button: true,
      label: 'Play $title',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 16 / 11,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    VideoThumbnail(
                      seed: id,
                      path: thumbnailPath,
                      icon: categoryIcon(categoryKey),
                      radius: r,
                    ),
                    if (favourite)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: hub.surfaceDark.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.favorite_rounded,
                            size: 20,
                            color: hub.accent,
                          ),
                        ),
                      ),
                    Positioned(
                      left: 10,
                      bottom: progress == null ? 10 : 22,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: hub.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: 30,
                          color: hub.onAccent,
                        ),
                      ),
                    ),
                    if (progress != null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 10,
                        child: KidsProgressStrip(value: progress!),
                      ),
                  ],
                ),
              ),
              if (showTitle) ...[
                const SizedBox(height: HubSpace.xs),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: hub.text.body,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The one focal poster at the top of the kids dashboard (KIDS-02).
class KidsHeroPoster extends StatelessWidget {
  const KidsHeroPoster({
    super.key,
    required this.id,
    required this.title,
    required this.onPlay,
    this.thumbnailPath,
    this.categoryKey,
    this.progress,
  });

  final String id;
  final String title;
  final VoidCallback onPlay;
  final String? thumbnailPath;
  final String? categoryKey;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Semantics(
      button: true,
      label: 'Play $title',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onPlay,
        child: AspectRatio(
          aspectRatio: 1.25,
          child: ClipRRect(
            borderRadius: hub.cardBorderRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                VideoThumbnail(
                  seed: id,
                  path: thumbnailPath,
                  icon: categoryIcon(categoryKey),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        hub.surfaceDark.withValues(alpha: 0),
                        hub.surfaceDark.withValues(alpha: 0.8),
                      ],
                      stops: const [0.45, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: HubSpace.lg,
                  right: HubSpace.lg,
                  bottom: HubSpace.lg,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: hub.text.title,
                            ),
                            if (progress != null) ...[
                              const SizedBox(height: HubSpace.sm),
                              KidsProgressStrip(value: progress!),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: HubSpace.md),
                      Container(
                        width: HubTouch.kidsHero,
                        height: HubTouch.kidsHero,
                        decoration: BoxDecoration(
                          color: hub.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: 56,
                          color: hub.onAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Big round category bubble with a literal icon (KIDS-03).
class KidsCategoryBubble extends StatelessWidget {
  const KidsCategoryBubble({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
    this.size = 84,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: size + 12,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: HubMotion.of(context, HubMotion.fast),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: selected ? hub.accent : hub.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: size * 0.5,
                  color: selected ? hub.onAccent : hub.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: hub.text.label,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ambient session-time ring: a soft ring that slowly empties. No ticking
/// numbers and no warnings (see docs/UX_RESEARCH.md, S5).
class KidsTimeRing extends StatelessWidget {
  const KidsTimeRing({
    super.key,
    required this.fraction,
    this.size = 48,
    this.semanticLabel,
  });

  /// Remaining time as 0..1.
  final double fraction;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Semantics(
      label: semanticLabel ?? 'Time left',
      value: '${(fraction.clamp(0.0, 1.0) * 100).round()}%',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(
            fraction: fraction.clamp(0.0, 1.0),
            track: hub.track,
            fill: hub.accent,
          ),
          child: Center(
            child: Icon(
              Icons.wb_sunny_rounded,
              size: size * 0.42,
              color: hub.accent,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.track,
    required this.fill,
  });
  final double fraction;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.12;
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, p);
    if (fraction > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * fraction,
        false,
        p..color = fill,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.fraction != fraction;
}

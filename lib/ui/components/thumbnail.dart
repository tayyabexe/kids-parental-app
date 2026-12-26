import 'dart:io';

import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Video thumbnail: the local file when it exists, otherwise generated art
/// (soft gradient, shapes and a big icon), so a card never looks broken.
class VideoThumbnail extends StatelessWidget {
  const VideoThumbnail({
    super.key,
    required this.seed,
    this.path,
    this.icon = Icons.movie_filter_rounded,
    this.radius = 0,
  });

  /// Stable string (video id or title) that picks the generated art.
  final String seed;
  final String? path;
  final IconData icon;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final file = path == null || path!.isEmpty ? null : File(path!);
    final art = ThumbnailArt(seed: seed, icon: icon);
    Widget child = art;
    if (file != null && file.existsSync()) {
      child = Image.file(
        file,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => art,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ExcludeSemantics(child: child),
    );
  }
}

/// Generated placeholder art built from shapes (no bundled images).
class ThumbnailArt extends StatelessWidget {
  const ThumbnailArt({super.key, required this.seed, required this.icon});

  final String seed;
  final IconData icon;

  static const _pairs = <List<Color>>[
    [Color(0xFF7F95EE), Color(0xFF3550B8)],
    [Color(0xFFB9C6FA), Color(0xFF6F7FD8)],
    [Color(0xFFD8B6EE), Color(0xFF9A5BC8)],
    [Color(0xFF8FD3D8), Color(0xFF3B8C95)],
    [Color(0xFFFFE9A6), Color(0xFFE8B33C)],
    [Color(0xFFF7C1A6), Color(0xFFD9744A)],
  ];

  @override
  Widget build(BuildContext context) {
    final h = seed.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
    final pair = _pairs[h % _pairs.length];
    return LayoutBuilder(
      builder: (context, box) {
        final s = box.biggest.shortestSide.isFinite
            ? box.biggest.shortestSide
            : 120.0;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: pair,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                right: -s * 0.25,
                top: -s * 0.2,
                child: Container(
                  width: s * 0.9,
                  height: s * 0.9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: HubPalette.white.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Positioned(
                left: -s * 0.15,
                bottom: -s * 0.3,
                child: Container(
                  width: s * 0.7,
                  height: s * 0.7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: HubPalette.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
              Center(
                child: Icon(
                  icon,
                  size: s * 0.42,
                  color: HubPalette.white.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

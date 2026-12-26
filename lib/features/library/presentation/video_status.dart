import 'package:kids_cartoon_hub/ui/material.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';

/// Status chip for a video, worded for parents.
StatusChip videoStatusChip(VideoItem v) {
  if (v.status == VideoStatus.ready && !v.isApproved) {
    return const StatusChip(label: 'Hidden from kids');
  }
  return switch (v.status) {
    VideoStatus.ready => const StatusChip(label: 'Ready', tone: ChipTone.ok),
    VideoStatus.queued => const StatusChip(label: 'Queued'),
    VideoStatus.downloading => const StatusChip(
      label: 'Downloading',
      tone: ChipTone.info,
    ),
    VideoStatus.failed => const StatusChip(
      label: 'Failed',
      tone: ChipTone.alert,
    ),
    VideoStatus.missing => const StatusChip(
      label: 'File missing',
      tone: ChipTone.alert,
    ),
  };
}

/// Category icon from the service's Material icon name, falling back to the
/// category id mapping.
IconData categoryIconFor(CategoryInfo? c, [String? id]) =>
    iconFromName(c?.iconName) ?? categoryIcon(c?.id ?? id);

IconData? iconFromName(String? name) => switch (name) {
  'school_rounded' => Icons.school_rounded,
  'pets_rounded' => Icons.pets_rounded,
  'explore_rounded' => Icons.explore_rounded,
  'sentiment_very_satisfied_rounded' => Icons.sentiment_very_satisfied_rounded,
  'favorite_rounded' => Icons.favorite_rounded,
  'star_rounded' => Icons.star_rounded,
  'music_note_rounded' => Icons.music_note_rounded,
  'auto_stories_rounded' => Icons.auto_stories_rounded,
  'park_rounded' => Icons.park_rounded,
  'rocket_launch_rounded' => Icons.rocket_launch_rounded,
  'directions_car_rounded' => Icons.directions_car_rounded,
  'palette_rounded' => Icons.palette_rounded,
  'sports_soccer_rounded' => Icons.sports_soccer_rounded,
  'bedtime_rounded' => Icons.bedtime_rounded,
  _ => null,
};

/// Icons a parent can pick for a custom category (literal pictures).
const categoryIconChoices = <String>[
  'star_rounded',
  'music_note_rounded',
  'auto_stories_rounded',
  'park_rounded',
  'rocket_launch_rounded',
  'directions_car_rounded',
  'palette_rounded',
  'sports_soccer_rounded',
  'bedtime_rounded',
  'pets_rounded',
];

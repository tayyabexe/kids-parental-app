import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'buttons.dart';
import 'tone.dart';

/// Shared layout for empty / error / success states. Adapts to the theme:
/// calm grey card in A, airy text on night in B, big friendly icon in C.
class HubStateView extends StatelessWidget {
  const HubStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.tone = StateTone.neutral,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;
  final StateTone tone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final c = BentoToneScope.maybeOf(context);
    final iconBg = switch (tone) {
      StateTone.alert => hub.alertSoft,
      StateTone.ok => hub.okSoft,
      StateTone.neutral =>
        c?.iconBg ?? (hub.isParent ? hub.surface : hub.surfaceAlt),
    };
    final iconFg = switch (tone) {
      StateTone.alert => hub.alertInk,
      StateTone.ok => hub.okInk,
      StateTone.neutral => c?.fg ?? hub.ink,
    };
    final big = hub.isKids ? 112.0 : (compact ? 56.0 : 72.0);

    return Semantics(
      container: true,
      liveRegion: tone != StateTone.neutral,
      child: Center(
        heightFactor: 1,
        child: Padding(
          padding: EdgeInsets.all(compact ? HubSpace.md : HubSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: big,
                  height: big,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: big * 0.46, color: iconFg),
                ),
              ),
              SizedBox(height: compact ? HubSpace.sm : HubSpace.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: (hub.isKids ? hub.text.title : hub.text.heading)
                    .copyWith(color: c?.fg),
              ),
              if (message != null) ...[
                const SizedBox(height: HubSpace.xs),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: hub.text.bodyMuted.copyWith(color: c?.fgMuted),
                  ),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: compact ? HubSpace.md : HubSpace.lg),
                PillButton(
                  label: actionLabel!,
                  icon: actionIcon,
                  onPressed: onAction,
                  variant: tone == StateTone.alert
                      ? PillVariant.alert
                      : PillVariant.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Tone of a [HubStateView].
enum StateTone { neutral, alert, ok }

class HubEmptyState extends StatelessWidget {
  const HubEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) => HubStateView(
    icon: icon,
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
    actionIcon: actionIcon,
    compact: compact,
  );
}

class HubErrorState extends StatelessWidget {
  const HubErrorState({
    super.key,
    this.title = 'Something went wrong',
    this.message,
    this.onRetry,
    this.retryLabel = 'Try again',
    this.icon = Icons.error_outline_rounded,
    this.compact = false,
  });

  final String title;
  final String? message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return HubStateView(
      icon: hub.isKids ? Icons.refresh_rounded : icon,
      title: title,
      message: message,
      actionLabel: onRetry == null ? null : retryLabel,
      onAction: onRetry,
      actionIcon: Icons.refresh_rounded,
      tone: hub.isKids ? StateTone.neutral : StateTone.alert,
      compact: compact,
    );
  }
}

class HubSuccessState extends StatelessWidget {
  const HubSuccessState({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) => HubStateView(
    icon: Icons.check_rounded,
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
    tone: StateTone.ok,
    compact: compact,
  );
}

/// Loading state: soft pulsing placeholder blocks shaped like the content
/// (bento cards in A, posters in C), or a quiet spinner in B. Static when
/// reduced motion is on.
class HubLoadingState extends StatefulWidget {
  const HubLoadingState({super.key, this.label = 'Loading', this.blocks = 4});

  final String label;
  final int blocks;

  @override
  State<HubLoadingState> createState() => _HubLoadingStateState();
}

class _HubLoadingStateState extends State<HubLoadingState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _c.stop();
      _c.value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    if (hub.isGlow) {
      return Semantics(
        label: widget.label,
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2, color: hub.ink),
          ),
        ),
      );
    }
    final base = hub.isParent ? hub.surface : hub.surfaceAlt;
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: Tween(begin: 0.55, end: 1.0).animate(_c),
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(hub.edge),
            children: [
              for (var i = 0; i < widget.blocks; i++) ...[
                Container(
                  height: hub.isKids
                      ? (i == 0 ? 220 : 150)
                      : (i.isEven ? 150 : 110),
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: hub.cardBorderRadius,
                  ),
                ),
                SizedBox(height: hub.gap),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Inline banner for warnings inside a screen (orange only when the parent
/// must act; info otherwise).
class HubBanner extends StatelessWidget {
  const HubBanner({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.info_outline_rounded,
    this.alert = false,
    this.action,
  });

  final String message;
  final String? title;
  final IconData icon;
  final bool alert;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final bg = alert
        ? hub.alertSoft
        : (hub.isParent ? hub.accentSoft : hub.surfaceAlt);
    final fg = alert
        ? hub.alertInk
        : (hub.isParent ? hub.onAccentSoft : hub.ink);
    return Semantics(
      container: true,
      liveRegion: alert,
      child: Container(
        padding: const EdgeInsets.all(HubSpace.md),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: hub.innerBorderRadius,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: fg, size: 22),
            const SizedBox(width: HubSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(title!, style: hub.text.cardTitle.copyWith(color: fg)),
                  Text(message, style: hub.text.label.copyWith(color: fg)),
                  if (action != null) ...[
                    const SizedBox(height: HubSpace.xs),
                    action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

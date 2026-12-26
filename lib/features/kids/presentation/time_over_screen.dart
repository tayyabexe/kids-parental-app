import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// "Screen time is over" (SESS-03) and the bedtime variant. Calm lavender
/// poster (Theme C bloom), a friendly scene built from shapes, nothing to
/// tap except the grown-up button, which asks for the PIN.
class TimeOverScreen extends ConsumerWidget {
  const TimeOverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(sessionStateProvider).valueOrNull;
    final sleep =
        s is SessionExpired && s.reason == SessionExpiredReason.outsideSchedule;
    return PopScope(
      canPop: false,
      child: HubThemeScope(
        variant: HubVariant.kids,
        calm: true,
        child: Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            return HubScaffold(
              body: LayoutBuilder(
                builder: (context, box) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(hub.edge),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (box.maxHeight - hub.edge * 2).clamp(0, double.infinity),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Scene(sleep: sleep),
                          const SizedBox(height: HubSpace.xl),
                          Semantics(
                            header: true,
                            liveRegion: true,
                            child: AccentHeadline(
                              lead: sleep ? 'It\'s ' : 'Screen time\nis ',
                              accent: sleep ? 'sleep time' : 'over!',
                              textAlign: TextAlign.center,
                              style: hub.text.display.copyWith(fontSize: 40),
                            ),
                          ),
                          const SizedBox(height: HubSpace.md),
                          Text(
                            sleep
                                ? 'The cartoons are resting too. See you tomorrow!'
                                : 'Great watching! Time to play something new.',
                            textAlign: TextAlign.center,
                            style: hub.text.body,
                          ),
                          const SizedBox(height: HubSpace.xxl),
                          PillButton(
                            key: const Key('time-over-grownup'),
                            label: 'Grown-ups',
                            icon: Icons.lock_outline_rounded,
                            variant: PillVariant.secondary,
                            semanticsLabel:
                                'Grown-ups: enter the PIN to add time or end Kids Mode',
                            onPressed: () => context.push(Routes.kidsExit),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Scene extends StatelessWidget {
  const _Scene({required this.sleep});
  final bool sleep;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: 260,
        height: 240,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: hub.surface,
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: hub.accentSoft,
                shape: BoxShape.circle,
              ),
            ),
            Icon(
              sleep ? Icons.nightlight_round : Icons.emoji_emotions_rounded,
              size: 96,
              color: hub.accent,
            ),
            for (final (dx, dy, size) in const [
              (-110.0, -80.0, 26.0),
              (100.0, -96.0, 18.0),
              (112.0, 60.0, 22.0),
              (-96.0, 84.0, 16.0),
            ])
              Transform.translate(
                offset: Offset(dx, dy),
                child: Icon(
                  Icons.star_rounded,
                  size: size,
                  color: hub.accent.withValues(alpha: 0.7),
                ),
              ),
            if (!sleep)
              Transform.translate(
                offset: const Offset(0, 104),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final i in const [
                      Icons.toys_rounded,
                      Icons.palette_rounded,
                      Icons.directions_run_rounded,
                    ])
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: hub.surfaceAlt,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(i, size: 24, color: hub.ink),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

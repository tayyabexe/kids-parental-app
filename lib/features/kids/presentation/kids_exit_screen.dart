import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/format.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../auth/presentation/screens/pin_gate_screen.dart';
import '../../auth/presentation/widgets/glow_frame.dart';

/// Parent exit from Kids Mode (SESS-04) and unlock after "Screen time is
/// over" (SESS-03). Theme B. PIN first, then: end, add time, or go back.
class KidsExitScreen extends ConsumerStatefulWidget {
  const KidsExitScreen({super.key});

  @override
  ConsumerState<KidsExitScreen> createState() => _KidsExitScreenState();
}

class _KidsExitScreenState extends ConsumerState<KidsExitScreen> {
  bool _verified = false;
  bool _busy = false;
  String? _error;

  bool get _expired =>
      ref.read(sessionStateProvider).valueOrNull is SessionExpired;

  void _backToKids() => context.go(_expired ? Routes.timeOver : Routes.kids);

  Future<void> _end() async {
    setState(() => _busy = true);
    try {
      await ref.read(sessionServiceProvider).end();
      if (mounted) context.go(Routes.parent);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _extend(Duration d) async {
    setState(() => _busy = true);
    try {
      await ref.read(sessionServiceProvider).extend(d);
      if (mounted) context.go(Routes.kids);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionStateProvider).valueOrNull;
    final expired = session is SessionExpired;
    final outsideSchedule =
        session is SessionExpired &&
        session.reason == SessionExpiredReason.outsideSchedule;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToKids();
      },
      child: GlowPage(
        onBack: _busy ? null : _backToKids,
        backLabel: 'Back to Kids Mode',
        children: [
          Builder(
            builder: (context) {
              final hub = HubTheme.of(context);
              return AccentHeadline(
                lead: _verified ? 'What would you ' : 'Grown-ups ',
                accent: _verified ? 'like to do?' : 'only',
                textAlign: TextAlign.center,
                style: hub.text.title,
              );
            },
          ),
          const SizedBox(height: HubSpace.sm),
          Builder(
            builder: (context) {
              final hub = HubTheme.of(context);
              final text = switch (session) {
                SessionActive(:final remaining) =>
                  '${formatDuration(remaining)} left in this session.',
                SessionExpired() when outsideSchedule =>
                  'It is outside the hours you set for watching.',
                SessionExpired() => 'Screen time is over.',
                _ => 'Kids Mode is not running.',
              };
              return Text(
                text,
                textAlign: TextAlign.center,
                style: hub.text.bodyMuted,
              );
            },
          ),
          const SizedBox(height: HubSpace.xl),
          if (!_verified)
            PinVerifier(
              prompt: 'Enter your parent PIN',
              onVerified: () => setState(() => _verified = true),
            )
          else ...[
            if (_error != null) ...[
              HubBanner(
                message: _error!,
                alert: true,
                icon: Icons.error_outline_rounded,
              ),
              const SizedBox(height: HubSpace.md),
            ],
            PillButton(
              key: const Key('exit-end-session'),
              label: 'End Kids Mode',
              icon: Icons.logout_rounded,
              large: true,
              expand: true,
              loading: _busy,
              onPressed: _busy ? null : _end,
            ),
            if (!outsideSchedule) ...[
              const SizedBox(height: HubSpace.lg),
              Builder(
                builder: (context) {
                  final hub = HubTheme.of(context);
                  return Text('Add time', style: hub.text.label);
                },
              ),
              const SizedBox(height: HubSpace.sm),
              Row(
                children: [
                  for (final m in const [15, 30, 60]) ...[
                    if (m != 15) const SizedBox(width: HubSpace.xs),
                    Expanded(
                      child: PillButton(
                        key: Key('exit-add-$m'),
                        label: '+${formatMinutesShort(m)}',
                        variant: PillVariant.secondary,
                        onPressed: _busy
                            ? null
                            : () => _extend(Duration(minutes: m)),
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (!expired) ...[
              const SizedBox(height: HubSpace.md),
              PillButton(
                label: 'Back to Kids Mode',
                variant: PillVariant.ghost,
                expand: true,
                onPressed: _busy ? null : _backToKids,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

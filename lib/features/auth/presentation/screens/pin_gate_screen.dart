import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../widgets/glow_frame.dart';
import '../widgets/pin_entry.dart';

/// Parent gate (AUTH-03/04), Theme B. Used on the way into the parent area.
class PinGateScreen extends ConsumerWidget {
  const PinGateScreen({super.key, this.next});

  final String? next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlowPage(
      onBack: () => context.go(Routes.home),
      children: [
        const AppMark(size: 56),
        const SizedBox(height: HubSpace.lg),
        Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            return AccentHeadline(
              lead: 'Grown-ups ',
              accent: 'only',
              textAlign: TextAlign.center,
              style: hub.text.title,
            );
          },
        ),
        const SizedBox(height: HubSpace.xl),
        PinVerifier(
          onVerified: () {
            final target = next != null && next!.startsWith(Routes.parent)
                ? next!
                : Routes.parent;
            context.go(target);
          },
        ),
      ],
    );
  }
}

/// PIN entry wired to [authNotifierProvider]: wrong-PIN messages, hint after
/// repeated tries and a live lockout countdown. Reused by the kids exit and
/// "Screen time is over" unlock.
class PinVerifier extends ConsumerStatefulWidget {
  const PinVerifier({
    super.key,
    required this.onVerified,
    this.prompt = 'Enter your parent PIN',
  });

  final VoidCallback onVerified;
  final String prompt;

  @override
  ConsumerState<PinVerifier> createState() => _PinVerifierState();
}

class _PinVerifierState extends ConsumerState<PinVerifier> {
  Timer? _ticker;
  String? _hint;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncTicker());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _syncTicker() {
    final s = ref.read(authNotifierProvider).valueOrNull;
    final locked = s?.status == AuthStatus.lockedOut;
    if (locked && _ticker == null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) async {
        await ref.read(authNotifierProvider.notifier).refreshLockout();
        if (!mounted) return;
        if (ref.read(authNotifierProvider).valueOrNull?.status !=
            AuthStatus.lockedOut) {
          _ticker?.cancel();
          _ticker = null;
        }
      });
    }
  }

  Future<bool> _submit(String pin) async {
    final ok = await ref.read(authNotifierProvider.notifier).verifyPin(pin);
    if (!mounted) return ok;
    if (ok) {
      widget.onVerified();
      return true;
    }
    final s = ref.read(authNotifierProvider).valueOrNull;
    if (s?.showHint == true && _hint == null) {
      final h = await ref.read(authNotifierProvider.notifier).getPinHint();
      if (mounted && h != null && h.isNotEmpty) setState(() => _hint = h);
    }
    _syncTicker();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authNotifierProvider);
    final s = auth.valueOrNull;
    final locked = s?.status == AuthStatus.lockedOut;
    String message;
    var isError = false;
    if (locked) {
      final secs = s!.remainingLockoutSeconds;
      message =
          'Too many tries. Try again in ${secs >= 60 ? '${(secs / 60).ceil()} min' : '$secs s'}.';
      isError = true;
    } else if (s != null && s.failedAttempts > 0) {
      message = s.attemptsBeforeLockout > 0 && s.attemptsBeforeLockout <= 2
          ? 'Wrong PIN. ${s.attemptsBeforeLockout} ${s.attemptsBeforeLockout == 1 ? 'try' : 'tries'} left before a short pause.'
          : 'Wrong PIN. Try again.';
      isError = true;
    } else {
      message = widget.prompt;
    }
    final hub = HubTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PinEntryPanel(
          onSubmit: _submit,
          message: message,
          messageIsError: isError,
          enabled: !locked,
        ),
        if (_hint != null && !locked) ...[
          const SizedBox(height: HubSpace.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: HubSpace.md,
              vertical: HubSpace.sm,
            ),
            decoration: BoxDecoration(
              color: hub.surfaceAlt,
              borderRadius: BorderRadius.circular(HubRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 18,
                  color: hub.inkMuted,
                ),
                const SizedBox(width: HubSpace.xs),
                Flexible(child: Text('Hint: $_hint', style: hub.text.label)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

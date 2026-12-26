import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../widgets/glow_frame.dart';
import '../widgets/pin_entry.dart';

/// Change PIN (AUTH-05), Theme B: current PIN, new PIN, confirm, hint.
class PinChangeScreen extends ConsumerStatefulWidget {
  const PinChangeScreen({super.key, this.onChangeComplete});

  final VoidCallback? onChangeComplete;

  @override
  ConsumerState<PinChangeScreen> createState() => _PinChangeScreenState();
}

class _PinChangeScreenState extends ConsumerState<PinChangeScreen> {
  int _step = 0; // 0 current, 1 new, 2 confirm, 3 hint, 4 done
  String _current = '';
  String _new = '';
  String? _message;
  bool _error = false;
  bool _saving = false;
  final _hint = TextEditingController();

  @override
  void dispose() {
    _hint.dispose();
    super.dispose();
  }

  Future<bool> _onPin(String pin) async {
    switch (_step) {
      case 0:
        final r = await ref.read(parentSecurityServiceProvider).verifyPin(pin);
        if (!mounted) return false;
        switch (r) {
          case PinVerifySuccess():
            setState(() {
              _current = pin;
              _step = 1;
              _message = null;
              _error = false;
            });
            return true;
          case PinVerifyIncorrect():
            setState(() {
              _message = 'That is not your current PIN.';
              _error = true;
            });
            return false;
          case PinVerifyLockedOut(:final remainingSeconds):
            setState(() {
              _message = 'Too many tries. Wait $remainingSeconds s.';
              _error = true;
            });
            return false;
        }
      case 1:
        setState(() {
          _new = pin;
          _step = 2;
          _message = null;
          _error = false;
        });
        return true;
      default:
        if (pin != _new) {
          setState(() {
            _step = 1;
            _new = '';
            _message = 'The new PINs did not match. Choose it again.';
            _error = true;
          });
          return false;
        }
        final existing = await ref
            .read(authNotifierProvider.notifier)
            .getPinHint();
        if (!mounted) return true;
        _hint.text = existing ?? '';
        setState(() {
          _step = 3;
          _message = null;
        });
        return true;
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await ref
        .read(authNotifierProvider.notifier)
        .changePin(
          currentPin: _current,
          newPin: _new,
          newHint: _hint.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) {
        _step = 4;
      } else {
        _step = 0;
        _message = 'Could not change the PIN. Start again.';
        _error = true;
      }
    });
    if (ok) widget.onChangeComplete?.call();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 4) {
      return GlowPage(
        children: [
          const HubSuccessState(
            title: 'PIN changed',
            message: 'Use your new PIN next time you open the parent area.',
          ),
          const SizedBox(height: HubSpace.lg),
          PillButton(
            label: 'Done',
            expand: true,
            large: true,
            onPressed: _close,
          ),
        ],
      );
    }
    return GlowPage(
      onBack: _close,
      children: [
        StepDots(step: _step.clamp(0, 3), count: 4),
        const SizedBox(height: HubSpace.lg),
        Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            final (lead, accent, body) = switch (_step) {
              0 => ('Your ', 'current', ' PIN first.'),
              1 => ('Choose a ', 'new PIN', '4 to 6 digits.'),
              2 => ('Confirm the ', 'new PIN', 'Type it once more.'),
              _ => (
                'Update your ',
                'hint',
                'Optional. Never write the PIN itself.',
              ),
            };
            return Column(
              children: [
                AccentHeadline(
                  lead: lead,
                  accent: accent,
                  tail: _step == 0 ? body : '',
                  textAlign: TextAlign.center,
                  style: hub.text.title,
                ),
                if (_step != 0) ...[
                  const SizedBox(height: HubSpace.sm),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: hub.text.bodyMuted,
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: HubSpace.xl),
        if (_step < 3)
          PinEntryPanel(
            key: ValueKey(_step),
            onSubmit: _onPin,
            message: _message,
            messageIsError: _error,
          )
        else ...[
          HubTextField(
            controller: _hint,
            label: 'PIN hint (optional)',
            maxLength: 60,
            leadingIcon: Icons.lightbulb_outline_rounded,
          ),
          const SizedBox(height: HubSpace.xl),
          PillButton(
            label: 'Save new PIN',
            expand: true,
            large: true,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ],
    );
  }
}

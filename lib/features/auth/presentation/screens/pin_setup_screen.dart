import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../widgets/glow_frame.dart';
import '../widgets/pin_entry.dart';

/// Mandatory first PIN (AUTH-01), Theme B: create, confirm, optional hint.
/// The router moves on to the Parent Dashboard once the PIN is stored.
class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key, this.onSetupComplete});

  /// Optional callback (tests); the router handles navigation otherwise.
  final VoidCallback? onSetupComplete;

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  int _step = 0; // 0 create, 1 confirm, 2 hint
  String _first = '';
  String? _message;
  bool _error = false;
  bool _saving = false;
  final _hint = TextEditingController();
  final _panelKey = GlobalKey<PinEntryPanelState>();

  @override
  void dispose() {
    _hint.dispose();
    super.dispose();
  }

  Future<bool> _onPin(String pin) async {
    if (_step == 0) {
      setState(() {
        _first = pin;
        _step = 1;
        _message = null;
        _error = false;
      });
      return true;
    }
    if (pin != _first) {
      setState(() {
        _step = 0;
        _first = '';
        _message = 'Those PINs did not match. Choose your PIN again.';
        _error = true;
      });
      return false;
    }
    setState(() {
      _step = 2;
      _message = null;
    });
    return true;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref
        .read(authNotifierProvider.notifier)
        .setupPin(pin: _first, hint: _hint.text.trim());
    if (!mounted) return;
    final state = ref.read(authNotifierProvider);
    if (state.hasError) {
      setState(() {
        _saving = false;
        _step = 0;
        _first = '';
        _message = 'Could not save the PIN. Please try again.';
        _error = true;
      });
      return;
    }
    widget.onSetupComplete?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GlowPage(
      glowAlignment: const Alignment(-0.9, 1.1),
      onBack: _step == 1
          ? () => setState(() {
              _step = 0;
              _first = '';
              _message = null;
            })
          : null,
      children: [
        StepDots(step: _step, count: 3),
        const SizedBox(height: HubSpace.lg),
        Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            final (lead, accent, body) = switch (_step) {
              0 => (
                'Create your ',
                'parent PIN',
                'Choose 4 to 6 digits. Only grown-ups can open settings, end Kids Mode or buy Premium with it.',
              ),
              1 => (
                'Type it ',
                'once more',
                'Enter the same PIN again to confirm it.',
              ),
              _ => (
                'Add a ',
                'hint',
                'Optional. Something that helps you remember the PIN, never the PIN itself. It stays on this phone.',
              ),
            };
            return Column(
              children: [
                AccentHeadline(
                  lead: lead,
                  accent: accent,
                  textAlign: TextAlign.center,
                  style: hub.text.title,
                ),
                const SizedBox(height: HubSpace.sm),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: hub.text.bodyMuted,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: HubSpace.xl),
        if (_step < 2)
          PinEntryPanel(
            key: _panelKey,
            onSubmit: _onPin,
            message: _message ?? (_step == 0 ? '4 to 6 digits' : null),
            messageIsError: _error,
          )
        else ...[
          HubTextField(
            controller: _hint,
            label: 'PIN hint (optional)',
            hint: 'e.g. our first flat',
            maxLength: 60,
            leadingIcon: Icons.lightbulb_outline_rounded,
          ),
          const SizedBox(height: HubSpace.xl),
          PillButton(
            label: 'Finish setup',
            large: true,
            expand: true,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
          const SizedBox(height: HubSpace.xs),
          PillButton(
            label: 'Skip the hint',
            variant: PillVariant.ghost,
            expand: true,
            onPressed: _saving
                ? null
                : () {
                    _hint.clear();
                    _save();
                  },
          ),
        ],
      ],
    );
  }
}

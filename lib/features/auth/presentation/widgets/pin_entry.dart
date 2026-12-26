import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// PIN length rules shown in the UI (AUTH-01: 4 to 6 digits). The service
/// validates again with `ParentSecurityService.isValidPin`.
abstract final class PinRules {
  static const int minLength = 4;
  static const int maxLength = 6;
}

/// Masked PIN entry (Theme B): dots, message line and keypad. Holds the
/// typed digits itself and calls [onSubmit] with 4 to 6 digits, either when
/// the confirm key is pressed or automatically at 6 digits. When
/// [onSubmit] returns false the digits are cleared and the dots shake.
class PinEntryPanel extends StatefulWidget {
  const PinEntryPanel({
    super.key,
    required this.onSubmit,
    this.message,
    this.messageIsError = false,
    this.enabled = true,
    this.busy = false,
  });

  final Future<bool> Function(String pin) onSubmit;
  final String? message;
  final bool messageIsError;
  final bool enabled;
  final bool busy;

  @override
  State<PinEntryPanel> createState() => PinEntryPanelState();
}

class PinEntryPanelState extends State<PinEntryPanel> {
  String _pin = '';
  int _errorTick = 0;
  bool _submitting = false;

  /// Clears the digits (e.g. when a flow moves to its next step).
  void clear() => setState(() => _pin = '');

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final ok = await widget.onSubmit(_pin);
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _pin = '';
      if (!ok) _errorTick++;
    });
  }

  void _onKey(String key) {
    if (!widget.enabled || widget.busy || _submitting) return;
    switch (key) {
      case 'backspace':
        if (_pin.isNotEmpty) {
          setState(() => _pin = _pin.substring(0, _pin.length - 1));
        }
      case 'clear':
        setState(() => _pin = '');
      case 'confirm':
        if (_pin.length >= PinRules.minLength) _submit();
      default:
        if (_pin.length < PinRules.maxLength) {
          setState(() => _pin += key);
          if (_pin.length == PinRules.maxLength) _submit();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final canConfirm = _pin.length >= PinRules.minLength;
    final slots = _pin.length < PinRules.minLength
        ? PinRules.minLength
        : PinRules.maxLength;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PinDots(length: slots, filled: _pin.length, errorTick: _errorTick),
        const SizedBox(height: HubSpace.md),
        SizedBox(
          height: 40,
          child: Center(
            child: widget.busy || _submitting
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: hub.ink,
                    ),
                  )
                : widget.message == null
                ? null
                : Semantics(
                    liveRegion: true,
                    child: Text(
                      widget.message!,
                      textAlign: TextAlign.center,
                      style: hub.text.label.copyWith(
                        color: widget.messageIsError
                            ? hub.alertInk
                            : hub.inkMuted,
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: HubSpace.sm),
        PinKeypad(
          onKeyTap: _onKey,
          enabled: widget.enabled && !widget.busy && !_submitting,
          showConfirm: true,
          confirmEnabled: canConfirm,
        ),
      ],
    );
  }
}

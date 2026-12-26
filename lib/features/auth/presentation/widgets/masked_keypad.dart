import 'package:kids_cartoon_hub/ui/components/pin_keypad.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Backwards-compatible name for the Theme B keypad ([PinKeypad]).
class MaskedKeypad extends StatelessWidget {
  const MaskedKeypad({super.key, required this.onKeyTap, this.enabled = true});

  final void Function(String key) onKeyTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) =>
      PinKeypad(onKeyTap: onKeyTap, enabled: enabled);
}

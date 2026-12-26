import 'dart:math' as math;

import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Masked numeric keypad (Theme B). Fires '0'..'9', 'backspace', 'clear'
/// and, when [showConfirm] is set, 'confirm' (for 5-6 digit PINs).
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onKeyTap,
    this.enabled = true,
    this.showConfirm = false,
    this.confirmEnabled = false,
  });

  final void Function(String key) onKeyTap;
  final bool enabled;
  final bool showConfirm;
  final bool confirmEnabled;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
  ];

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final keySize = math.min(76.0, math.max(56.0, (box.maxWidth - 48) / 3));
        Widget key(String k) => _PinKey(
          keyValue: k,
          size: keySize,
          onTap: !enabled || (k == 'confirm' && !confirmEnabled)
              ? null
              : () => onKeyTap(k),
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final row in _rows)
              Padding(
                padding: const EdgeInsets.only(bottom: HubSpace.sm),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [for (final k in row) key(k)],
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                key(showConfirm ? 'clear' : 'clear'),
                key('0'),
                key(showConfirm && confirmEnabled ? 'confirm' : 'backspace'),
              ],
            ),
            if (showConfirm && confirmEnabled)
              Padding(
                padding: const EdgeInsets.only(top: HubSpace.xs),
                child: TextButton.icon(
                  onPressed: enabled ? () => onKeyTap('backspace') : null,
                  icon: Icon(
                    Icons.backspace_outlined,
                    size: 18,
                    color: hub.inkMuted,
                  ),
                  label: Text('Delete', style: hub.text.label),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.keyValue, required this.size, this.onTap});

  final String keyValue;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final disabled = onTap == null;
    final fg = disabled ? hub.inkMuted.withValues(alpha: 0.5) : hub.ink;
    final isDigit = int.tryParse(keyValue) != null;

    Widget child;
    String label;
    switch (keyValue) {
      case 'backspace':
        child = Icon(Icons.backspace_outlined, size: 24, color: fg);
        label = 'Delete';
      case 'clear':
        child = Text(
          'CLR',
          style: hub.text.label.copyWith(color: fg, letterSpacing: 1),
        );
        label = 'Clear';
      case 'confirm':
        child = Icon(
          Icons.arrow_forward_rounded,
          size: 26,
          color: hub.onAccent,
        );
        label = 'Confirm';
      default:
        child = Text(
          keyValue,
          style: HubType.urbanist(28, fg, weight: FontWeight.w300),
        );
        label = keyValue;
    }

    final bg = keyValue == 'confirm'
        ? hub.accent
        : isDigit
        ? hub.surfaceAlt
        : Colors.transparent;

    return Semantics(
      button: true,
      enabled: !disabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

/// Row of masked PIN dots. Shakes gently on [errorTick] change unless reduced
/// motion is on.
class PinDots extends StatefulWidget {
  const PinDots({
    super.key,
    required this.length,
    required this.filled,
    this.errorTick = 0,
  });

  final int length;
  final int filled;
  final int errorTick;

  @override
  State<PinDots> createState() => _PinDotsState();
}

class _PinDotsState extends State<PinDots> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  @override
  void didUpdateWidget(PinDots old) {
    super.didUpdateWidget(old);
    if (old.errorTick != widget.errorTick) {
      final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduce) _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Semantics(
      label: '${widget.filled} of ${widget.length} digits entered',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _shake,
        builder: (context, child) {
          final t = _shake.value;
          final dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(widget.length, (i) {
            final on = i < widget.filled;
            return AnimatedContainer(
              duration: HubMotion.of(context, HubMotion.fast),
              margin: const EdgeInsets.symmetric(horizontal: 9),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? hub.ink : Colors.transparent,
                border: Border.all(
                  color: on ? hub.ink : hub.inkMuted,
                  width: 1.5,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

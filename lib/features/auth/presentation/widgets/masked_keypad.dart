import 'package:kids_cartoon_hub/ui/material.dart';

/// A child-safe, shoulder-surf-resistant numeric keypad.
///
/// Renders digits 0–9, a backspace key, and a clear key.
/// Each tap fires [onKeyTap] with the pressed character:
///   - '0'–'9' for digit keys
///   - 'backspace' for the delete key
///   - 'clear' for the clear key
class MaskedKeypad extends StatelessWidget {
  const MaskedKeypad({
    super.key,
    required this.onKeyTap,
    this.enabled = true,
  });

  final void Function(String key) onKeyTap;
  final bool enabled;

  static const double _minTouchTarget = 72.0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['clear', '0', 'backspace'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: row.map((key) {
            return _KeyButton(
              keyValue: key,
              onTap: enabled ? () => onKeyTap(key) : null,
              colorScheme: colorScheme,
              minSize: _minTouchTarget,
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.keyValue,
    required this.onTap,
    required this.colorScheme,
    required this.minSize,
  });

  final String keyValue;
  final VoidCallback? onTap;
  final ColorScheme colorScheme;
  final double minSize;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onTap == null;

    Widget child;
    if (keyValue == 'backspace') {
      child = Icon(
        Icons.backspace_outlined,
        size: 26,
        color: isDisabled
            ? colorScheme.onSurface.withValues(alpha: 0.38)
            : colorScheme.onSurface,
      );
    } else if (keyValue == 'clear') {
      child = Text(
        'CLR',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: isDisabled
              ? colorScheme.onSurface.withValues(alpha: 0.38)
              : colorScheme.error,
        ),
      );
    } else {
      child = Text(
        keyValue,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: isDisabled
              ? colorScheme.onSurface.withValues(alpha: 0.38)
              : colorScheme.onSurface,
        ),
      );
    }

    return SizedBox(
      width: minSize,
      height: minSize,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(minSize / 2),
          child: Ink(
            decoration: BoxDecoration(
              color: isDisabled
                  ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.38)
                  : colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}


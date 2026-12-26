import 'dart:async';

import 'package:kids_cartoon_hub/ui/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/parent_security_service.dart';
import '../auth_notifier.dart';
import 'masked_keypad.dart';

/// A modal barrier that asks the parent to verify their PIN.
///
/// Returns `true` via [Navigator.pop] when authentication succeeds.
/// Returns `false` (or is dismissed) if the user cancels.
///
/// Usage:
/// ```dart
/// final ok = await showPinGateDialog(context);
/// if (ok == true) { /* proceed */ }
/// ```
Future<bool> showPinGateDialog(
  BuildContext context, {
  String title = 'Parent Access',
  String subtitle = 'Enter your 4-digit PIN to continue.',
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PinGateDialog(title: title, subtitle: subtitle),
  );
  return result ?? false;
}

class PinGateDialog extends ConsumerStatefulWidget {
  const PinGateDialog({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  ConsumerState<PinGateDialog> createState() => _PinGateDialogState();
}

class _PinGateDialogState extends ConsumerState<PinGateDialog>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  String? _errorMessage;
  bool _showHint = false;
  String? _hintText;
  int _remainingLockout = 0;
  Timer? _countdownTimer;
  bool _isVerifying = false;

  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
    _loadLockoutState();
  }

  Future<void> _loadLockoutState() async {
    final service = ref.read(parentSecurityServiceProvider);
    final remaining = await service.getRemainingLockoutSeconds();
    if (remaining > 0) {
      _startCountdown(remaining);
    }
  }

  void _startCountdown(int seconds) {
    setState(() {
      _remainingLockout = seconds;
      _errorMessage = null;
    });
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _remainingLockout--;
      });
      if (_remainingLockout <= 0) {
        timer.cancel();
        setState(() {
          _remainingLockout = 0;
          _errorMessage = null;
          _pin = '';
        });
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _onKeyTap(String key) {
    if (_isVerifying || _remainingLockout > 0) return;

    setState(() {
      _errorMessage = null;
      if (key == 'backspace') {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      } else if (key == 'clear') {
        _pin = '';
      } else if (_pin.length < 4) {
        _pin += key;
      }
    });

    if (_pin.length == 4) {
      _submitPin();
    }
  }

  Future<void> _submitPin() async {
    setState(() => _isVerifying = true);

    final service = ref.read(parentSecurityServiceProvider);
    final result = await service.verifyPin(_pin);

    if (!mounted) return;

    switch (result) {
      case PinVerifySuccess():
        Navigator.of(context).pop(true);

      case PinVerifyIncorrect(:final showHint):
        setState(() {
          _pin = '';
          _isVerifying = false;
          _errorMessage = 'Incorrect PIN. Try again.';
          _showHint = showHint;
        });
        if (showHint && _hintText == null) {
          _hintText = await service.getPinHint();
          if (mounted) setState(() {});
        }
        await _shakeController.forward(from: 0);

      case PinVerifyLockedOut(:final remainingSeconds):
        setState(() {
          _pin = '';
          _isVerifying = false;
          _errorMessage = null;
        });
        _startCountdown(remainingSeconds);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isLocked = _remainingLockout > 0;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Column(
        children: [
          Icon(Icons.lock_outline, size: 36, color: colorScheme.primary),
          const SizedBox(height: 8),
          Text(
            widget.title,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            widget.subtitle,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // PIN Dot Indicators
          AnimatedBuilder(
            animation: _shakeAnimation,
            builder: (context, child) {
              final offset = _shakeAnimation.value == 0
                  ? 0.0
                  : (8 * (0.5 - (_shakeAnimation.value % 0.5)) * 2).abs() *
                      (_shakeController.value < 0.5 ? 1 : -1);
              return Transform.translate(
                offset: Offset(offset, 0),
                child: child,
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                final filled = i < _pin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                    border: Border.all(
                      color: colorScheme.outline,
                      width: filled ? 0 : 1.5,
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 12),

          // Error / Lockout message
          if (isLocked) ...[
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_outlined,
                      size: 18, color: colorScheme.onErrorContainer),
                  const SizedBox(width: 6),
                  Text(
                    'Try again in ${_remainingLockout}s',
                    style: TextStyle(
                        color: colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ] else if (_errorMessage != null) ...[
            Text(
              _errorMessage!,
              style: TextStyle(
                  color: colorScheme.error, fontWeight: FontWeight.w500),
            ),
          ] else ...[
            const SizedBox(height: 24),
          ],

          // Hint button
          if (_showHint && _hintText != null && _hintText!.isNotEmpty) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('PIN Hint'),
                    content: Text(_hintText!),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Got it'),
                      ),
                    ],
                  ),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lightbulb_outline,
                      size: 16, color: colorScheme.tertiary),
                  const SizedBox(width: 4),
                  Text(
                    'Show Hint',
                    style: TextStyle(
                        color: colorScheme.tertiary,
                        decoration: TextDecoration.underline,
                        fontSize: 13),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Keypad
          MaskedKeypad(
            onKeyTap: _onKeyTap,
            enabled: !isLocked && !_isVerifying,
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}


import 'package:kids_cartoon_hub/ui/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_notifier.dart';
import '../widgets/masked_keypad.dart';

/// Three-step PIN setup flow:
///  Step 1 — Create 4-digit PIN
///  Step 2 — Confirm PIN
///  Step 3 — Add security hint
///
/// On completion, calls [onSetupComplete] (defaults to popping the route).
class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key, this.onSetupComplete});

  /// Called when setup finishes. If null, [Navigator.pop] is used.
  final VoidCallback? onSetupComplete;

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  int _step = 1; // 1 = create, 2 = confirm, 3 = hint
  String _firstPin = '';
  String _currentPin = '';
  String? _errorMessage;
  bool _isSaving = false;

  final TextEditingController _hintController = TextEditingController();

  @override
  void dispose() {
    _hintController.dispose();
    super.dispose();
  }

  void _onKeyTap(String key) {
    if (_isSaving) return;
    setState(() {
      _errorMessage = null;
      if (key == 'backspace') {
        if (_currentPin.isNotEmpty) {
          _currentPin = _currentPin.substring(0, _currentPin.length - 1);
        }
      } else if (key == 'clear') {
        _currentPin = '';
      } else if (_currentPin.length < 4) {
        _currentPin += key;
      }
    });

    if (_currentPin.length == 4) {
      _advance();
    }
  }

  void _advance() {
    if (_step == 1) {
      setState(() {
        _firstPin = _currentPin;
        _currentPin = '';
        _step = 2;
      });
    } else if (_step == 2) {
      if (_currentPin == _firstPin) {
        setState(() {
          _currentPin = '';
          _step = 3;
        });
      } else {
        setState(() {
          _errorMessage = 'PINs do not match. Try again.';
          _currentPin = '';
          _firstPin = '';
          _step = 1;
        });
      }
    }
  }

  Future<void> _savePin() async {
    setState(() => _isSaving = true);
    final hint = _hintController.text.trim();
    await ref
        .read(authNotifierProvider.notifier)
        .setupPin(pin: _firstPin, hint: hint);

    if (!mounted) return;
    if (widget.onSetupComplete != null) {
      widget.onSetupComplete!();
    } else {
      Navigator.of(context).pop();
    }
  }

  String get _stepTitle {
    switch (_step) {
      case 1:
        return 'Create Your Parent PIN';
      case 2:
        return 'Confirm Your PIN';
      case 3:
        return 'Add a Security Hint';
      default:
        return '';
    }
  }

  String get _stepSubtitle {
    switch (_step) {
      case 1:
        return 'Choose a 4-digit PIN to protect the Parent Dashboard.';
      case 2:
        return 'Enter the same PIN again to confirm.';
      case 3:
        return 'Add a memorable hint to help you recall your PIN later.\nThis hint is stored locally and never shared.';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Up Parent PIN'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Step indicator
                _StepIndicator(currentStep: _step, totalSteps: 3),

                const SizedBox(height: 32),

                Icon(
                  _step == 3 ? Icons.lightbulb_outline : Icons.lock_outline,
                  size: 48,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 16),

                Text(
                  _stepTitle,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _stepSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                if (_step == 1 || _step == 2) ...[
                  // PIN dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final filled = i < _currentPin.length;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                          border: filled
                              ? null
                              : Border.all(color: colorScheme.outline, width: 1.5),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 16),

                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                            color: colorScheme.error,
                            fontWeight: FontWeight.w500),
                      ),
                    ),

                  const SizedBox(height: 16),

                  MaskedKeypad(onKeyTap: _onKeyTap),
                ],

                if (_step == 3) ...[
                  TextField(
                    controller: _hintController,
                    maxLength: 60,
                    decoration: InputDecoration(
                      hintText: 'e.g. Favourite cartoon, childhood pet…',
                      labelText: 'Security Hint (optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.edit_outlined),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    autofocus: true,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _savePin,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(_isSaving ? 'Saving…' : 'Complete Setup'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _isSaving ? null : _savePin,
                    child: const Text('Skip hint and finish'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentStep, required this.totalSteps});

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps, (i) {
        final active = i + 1 == currentStep;
        final done = i + 1 < currentStep;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 10,
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: done || active
                ? colorScheme.primary
                : colorScheme.outlineVariant,
          ),
        );
      }),
    );
  }
}


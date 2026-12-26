import 'package:kids_cartoon_hub/ui/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/parent_security_service.dart';
import '../auth_notifier.dart';
import '../widgets/masked_keypad.dart';

/// Three-step PIN change flow:
///  Step 1 — Verify current PIN
///  Step 2 — Enter new PIN
///  Step 3 — Confirm new PIN
///
/// An optional Step 4 lets the parent update the security hint.
class PinChangeScreen extends ConsumerStatefulWidget {
  const PinChangeScreen({super.key, this.onChangeComplete});

  final VoidCallback? onChangeComplete;

  @override
  ConsumerState<PinChangeScreen> createState() => _PinChangeScreenState();
}

class _PinChangeScreenState extends ConsumerState<PinChangeScreen> {
  int _step = 1; // 1=verify current, 2=new PIN, 3=confirm, 4=hint
  String _currentPin = '';
  String _newPin = '';
  String _confirmPin = '';
  String? _errorMessage;
  bool _isSaving = false;

  final TextEditingController _hintController = TextEditingController();

  @override
  void dispose() {
    _hintController.dispose();
    super.dispose();
  }

  String get _activePinBuffer {
    switch (_step) {
      case 1:
        return _currentPin;
      case 2:
        return _newPin;
      case 3:
        return _confirmPin;
      default:
        return '';
    }
  }

  void _setActivePinBuffer(String val) {
    setState(() {
      switch (_step) {
        case 1:
          _currentPin = val;
        case 2:
          _newPin = val;
        case 3:
          _confirmPin = val;
        default:
          break;
      }
    });
  }

  void _onKeyTap(String key) {
    if (_isSaving || _step == 4) return;
    setState(() => _errorMessage = null);

    final buf = _activePinBuffer;
    String updated;
    if (key == 'backspace') {
      updated = buf.isNotEmpty ? buf.substring(0, buf.length - 1) : buf;
    } else if (key == 'clear') {
      updated = '';
    } else if (buf.length < 4) {
      updated = buf + key;
    } else {
      updated = buf;
    }
    _setActivePinBuffer(updated);

    if (updated.length == 4) {
      _advance(updated);
    }
  }

  Future<void> _advance(String pin) async {
    if (_step == 1) {
      // Verify current PIN
      setState(() => _isSaving = true);
      final service = ref.read(parentSecurityServiceProvider);
      final result = await service.verifyPin(pin);
      if (!mounted) return;
      setState(() => _isSaving = false);

      if (result is PinVerifySuccess) {
        setState(() {
          _step = 2;
          _newPin = '';
        });
      } else if (result is PinVerifyIncorrect) {
        setState(() {
          _errorMessage = 'Current PIN is incorrect. Try again.';
          _currentPin = '';
        });
      } else if (result is PinVerifyLockedOut) {
        setState(() {
          _errorMessage =
              'Too many attempts. Try again in ${(result as PinVerifyLockedOut).remainingSeconds}s.';
          _currentPin = '';
        });
      }
    } else if (_step == 2) {
      setState(() {
        _step = 3;
        _confirmPin = '';
      });
    } else if (_step == 3) {
      if (pin == _newPin) {
        setState(() {
          _step = 4;
        });
        // Prefill existing hint
        final existing =
            await ref.read(authNotifierProvider.notifier).getPinHint();
        if (mounted && existing != null) {
          _hintController.text = existing;
        }
      } else {
        setState(() {
          _errorMessage = 'PINs do not match. Please re-enter your new PIN.';
          _newPin = '';
          _confirmPin = '';
          _step = 2;
        });
      }
    }
  }

  Future<void> _saveChange() async {
    setState(() => _isSaving = true);
    final success = await ref.read(authNotifierProvider.notifier).changePin(
          currentPin: _currentPin,
          newPin: _newPin,
          newHint: _hintController.text.trim().isEmpty
              ? null
              : _hintController.text.trim(),
        );
    if (!mounted) return;
    if (success) {
      if (widget.onChangeComplete != null) {
        widget.onChangeComplete!();
      } else {
        Navigator.of(context).pop(true);
      }
    } else {
      setState(() {
        _isSaving = false;
        _errorMessage = 'Could not update PIN. Please try again.';
      });
    }
  }

  String get _stepTitle {
    switch (_step) {
      case 1:
        return 'Verify Current PIN';
      case 2:
        return 'Enter New PIN';
      case 3:
        return 'Confirm New PIN';
      case 4:
        return 'Update Security Hint';
      default:
        return '';
    }
  }

  String get _stepSubtitle {
    switch (_step) {
      case 1:
        return 'Enter your existing 4-digit PIN to continue.';
      case 2:
        return 'Choose a new 4-digit PIN.';
      case 3:
        return 'Enter the new PIN again to confirm.';
      case 4:
        return 'Optionally update your hint to match the new PIN.';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final showKeypad = _step >= 1 && _step <= 3;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Parent PIN'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Step indicator (steps 1–4)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (i) {
                    final active = i + 1 == _step;
                    final done = i + 1 < _step;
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
                ),

                const SizedBox(height: 32),

                Icon(
                  _step == 4 ? Icons.lightbulb_outline : Icons.lock_reset,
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

                if (showKeypad) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final filled = i < _activePinBuffer.length;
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
                              : Border.all(
                                  color: colorScheme.outline, width: 1.5),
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
                        textAlign: TextAlign.center,
                      ),
                    ),

                  const SizedBox(height: 16),

                  MaskedKeypad(
                    onKeyTap: _onKeyTap,
                    enabled: !_isSaving,
                  ),
                ],

                if (_step == 4) ...[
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
                      onPressed: _isSaving ? null : _saveChange,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(_isSaving ? 'Saving…' : 'Save New PIN'),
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
                    onPressed: _isSaving ? null : _saveChange,
                    child: const Text('Skip hint update'),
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


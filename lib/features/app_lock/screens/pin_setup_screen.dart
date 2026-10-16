import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../shared/widgets/app_logo_badge.dart';
import '../../../shared/widgets/auth_background.dart';
import '../../../state/auth_lock_provider.dart';
import '../../../state/profile_provider.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  final bool isInitialSetup;

  const PinSetupScreen({
    super.key,
    this.isInitialSetup = false,
  });

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  int _pinLength = 4; // 4 or 6 digits
  String _enteredPin = '';
  String _confirmedPin = '';
  bool _isConfirming = false;
  String? _errorMessage;

  void _onDigitPressed(String digit) {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }

    if (!_isConfirming) {
      if (_enteredPin.length < _pinLength) {
        setState(() => _enteredPin += digit);
        if (_enteredPin.length == _pinLength) {
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) setState(() => _isConfirming = true);
          });
        }
      }
    } else {
      if (_confirmedPin.length < _pinLength) {
        setState(() => _confirmedPin += digit);
        if (_confirmedPin.length == _pinLength) {
          _verifyAndSave();
        }
      }
    }
  }

  void _onBackspace() {
    if (!_isConfirming) {
      if (_enteredPin.isNotEmpty) {
        setState(() {
          _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
          _errorMessage = null;
        });
      }
    } else {
      if (_confirmedPin.isNotEmpty) {
        setState(() {
          _confirmedPin = _confirmedPin.substring(0, _confirmedPin.length - 1);
          _errorMessage = null;
        });
      } else {
        setState(() {
          _isConfirming = false;
          _errorMessage = null;
        });
      }
    }
  }

  Future<void> _verifyAndSave() async {
    if (_enteredPin == _confirmedPin) {
      // 1. Securely save salted hash into preferences
      await PreferencesRepository.instance.savePin(_confirmedPin);

      // 2. Update profile state
      final currentProfile = ref.read(profileProvider);
      ref.read(profileProvider.notifier).completeProfileSetup(
            name: currentProfile.displayName,
            avatar: currentProfile.avatar,
            accentColor: currentProfile.accentColorValue,
            lockEnabled: true,
          );
      ref.read(profileProvider.notifier).setHasPinConfigured(true);

      // 3. Mark session unlocked
      ref.read(authLockProvider.notifier).unlockDirectly();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN successfully configured!')),
      );

      if (widget.isInitialSetup) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.main,
          (route) => false,
        );
      } else {
        Navigator.of(context).pop(true);
      }
    } else {
      setState(() {
        _errorMessage = 'PINs did not match. Please try again.';
        _confirmedPin = '';
        _enteredPin = '';
        _isConfirming = false;
      });
    }
  }

  void _setPinLength(int length) {
    if (_pinLength != length) {
      setState(() {
        _pinLength = length;
        _enteredPin = '';
        _confirmedPin = '';
        _isConfirming = false;
        _errorMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentCode = _isConfirming ? _confirmedPin : _enteredPin;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: !widget.isInitialSetup,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (widget.isInitialSetup) {
          // If in initial setup, return to ProfileSetup screen so user can re-configure
          Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
        }
      },
      child: AuthBackground(
        appBar: AppBar(
          title: Text('Set $_pinLength-Digit PIN'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (widget.isInitialSetup) {
                Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),

              // PIN Length Selector: 4 Digits / 6 Digits
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.cardBorderDark : const Color(0xFFE0E7FF),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildLengthTab(4, '4 Digits', isDark),
                    _buildLengthTab(6, '6 Digits', isDark),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // App Logo Squircle Badge
              const AppLogoBadge(
                size: 70,
                iconSize: 36,
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                _isConfirming ? 'Confirm your PIN' : 'Create a $_pinLength-digit PIN',
                style: TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.textPrimaryDark : const Color(0xFF1E1B4B),
                ),
              ),
              const SizedBox(height: 6),

              // Subtitle
              Text(
                _isConfirming
                    ? 'Re-enter your PIN to verify'
                    : 'This PIN will be used to unlock your app',
                style: TextStyle(
                  fontFamily: AppTypography.bodyFont,
                  fontSize: 13.5,
                  color: isDark ? AppColors.textSecondaryDark : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 24),

              // Masked dots indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pinLength, (index) {
                  final isFilled = index < currentCode.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 7),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isFilled
                          ? (isDark ? const Color(0xFFA5B4FC) : const Color(0xFF1E1B4B))
                          : Colors.transparent,
                      border: Border.all(
                        color: isFilled
                            ? (isDark ? const Color(0xFFA5B4FC) : const Color(0xFF1E1B4B))
                            : (isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8)),
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // Numeric Keypad
              _buildKeypad(isDark),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLengthTab(int length, String label, bool isDark) {
    final isSelected = _pinLength == length;
    return GestureDetector(
      onTap: () => _setPinLength(length),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF6366F1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.bodyFont,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : (isDark ? AppColors.textSecondaryDark : const Color(0xFF4338CA)),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad(bool isDark) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['1', '2', '3'].map((d) => _buildKeypadButton(d, isDark)).toList(),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['4', '5', '6'].map((d) => _buildKeypadButton(d, isDark)).toList(),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['7', '8', '9'].map((d) => _buildKeypadButton(d, isDark)).toList(),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(width: 70, height: 70), // Empty spacer
              _buildKeypadButton('0', isDark),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _onBackspace,
                  borderRadius: BorderRadius.circular(36),
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? AppColors.surfaceDark.withValues(alpha: 0.6)
                          : const Color(0xFFF8FAFC),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.backspace_outlined,
                        size: 26,
                        color: isDark ? AppColors.textSecondaryDark : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeypadButton(String digit, bool isDark) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onDigitPressed(digit),
        borderRadius: BorderRadius.circular(36),
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? AppColors.surfaceVariantDark : Colors.white,
            border: Border.all(
              color: isDark ? AppColors.cardBorderDark : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              digit,
              style: TextStyle(
                fontFamily: AppTypography.headingFont,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : const Color(0xFF1E293B),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

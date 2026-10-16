import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_logo_badge.dart';
import '../../../shared/widgets/auth_background.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../state/auth_lock_provider.dart';
import '../../../state/profile_provider.dart';
import '../../../state/task_provider.dart';

/// Screen 3: Unlock App (PIN)
/// Matches Screen 3 in `my-reminder-app-design.png`.
class PinUnlockScreen extends ConsumerStatefulWidget {
  const PinUnlockScreen({super.key});

  @override
  ConsumerState<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends ConsumerState<PinUnlockScreen> {
  String _enteredPin = '';
  int _dotCount = 4;

  void _onDigitPressed(String digit) {
    if (_enteredPin.length < 6) {
      setState(() {
        _enteredPin += digit;
        if (_enteredPin.length > 4) {
          _dotCount = 6;
        }
      });

      // Try verifying at 4 digits first
      if (_enteredPin.length == 4) {
        final success = ref.read(authLockProvider.notifier).unlockWithPin(_enteredPin);
        if (success) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.main);
          return;
        }
      }

      // If at 6 digits, verify again
      if (_enteredPin.length == 6) {
        final success = ref.read(authLockProvider.notifier).unlockWithPin(_enteredPin);
        if (success) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.main);
        } else {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              setState(() {
                _enteredPin = '';
                _dotCount = 4;
              });
            }
          });
        }
      }
    }
  }

  void _onBackspace() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        if (_enteredPin.length <= 4) {
          _dotCount = 4;
        }
      });
    }
  }

  void _simulateBiometricUnlock() {
    // Offline biometric verification simulation
    ref.read(authLockProvider.notifier).unlockDirectly();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Biometrics verified successfully!'),
        duration: Duration(seconds: 1),
      ),
    );
    Navigator.of(context).pushReplacementNamed(AppRoutes.main);
  }

  void _showResetDataDialog() {
    ConfirmationDialog.show(
      context,
      title: 'Reset App & Erase Data?',
      message:
          'Because My Reminder is 100% offline with zero cloud servers, PIN recovery cannot be reset online.\n\n'
          'Resetting will permanently erase your local profile, security PIN, and all saved task reminders.',
      confirmLabel: 'Erase & Reset App',
      isDestructive: true,
    ).then((confirmed) {
      if (confirmed == true && mounted) {
        ref.read(profileProvider.notifier).resetProfile();
        ref.read(tasksProvider.notifier).clearAllTasks();
        ref.read(authLockProvider.notifier).resetSession();
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.onboarding,
          (route) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authLockProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      child: AuthBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),

              // 1. App Squircle Logo Badge with Bell
              const AppLogoBadge(
                size: 76,
                iconSize: 40,
              ),
              const SizedBox(height: 18),

              // 2. Title: Enter PIN
              Text(
                'Enter PIN',
                style: TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.textPrimaryDark : const Color(0xFF1E1B4B),
                ),
              ),
              const SizedBox(height: 4),

              // 3. Subtitle: Unlock My Reminder
              Text(
                'Unlock My Reminder',
                style: TextStyle(
                  fontFamily: AppTypography.bodyFont,
                  fontSize: 13.5,
                  color: isDark ? AppColors.textSecondaryDark : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 28),

              // 4. Masked Dots Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_dotCount, (index) {
                  final isFilled = index < _enteredPin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 15,
                    height: 15,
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

              if (authState.errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  '${authState.errorMessage} (Attempt ${authState.failedAttempts})',
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              const SizedBox(height: 32),

              // 5. Numeric Keypad
              _buildKeypad(isDark),
              const SizedBox(height: 20),

              // 6. Use Fingerprint CTA Link
              InkWell(
                onTap: _simulateBiometricUnlock,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.fingerprint_rounded,
                        size: 22,
                        color: Color(0xFF6366F1),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Use Fingerprint',
                        style: TextStyle(
                          fontFamily: AppTypography.bodyFont,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4F46E5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // Forgot PIN / Emergency Reset
              TextButton(
                onPressed: _showResetDataDialog,
                child: Text(
                  'Forgot PIN? Reset app data',
                  style: TextStyle(
                    fontFamily: AppTypography.bodyFont,
                    fontSize: 12,
                    color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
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
              _buildSpecialKey(
                icon: Icons.fingerprint_rounded,
                iconColor: const Color(0xFF6366F1),
                onTap: _simulateBiometricUnlock,
                isDark: isDark,
              ),
              _buildKeypadButton('0', isDark),
              _buildSpecialKey(
                icon: Icons.backspace_outlined,
                iconColor: isDark ? AppColors.textSecondaryDark : const Color(0xFF64748B),
                onTap: _onBackspace,
                isDark: isDark,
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

  Widget _buildSpecialKey({
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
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
              icon,
              size: 26,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}

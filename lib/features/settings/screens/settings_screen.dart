import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/category_model.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../state/auth_lock_provider.dart';
import '../../../state/profile_provider.dart';
import '../../../state/task_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showCategoriesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Available Categories',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Organize your reminders into clear, pastel-coded categories.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondaryLight),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: CategoryModel.defaults.map((cat) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: cat.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: cat.color.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat.icon, size: 16, color: cat.color),
                        const SizedBox(width: 6),
                        Text(
                          cat.name,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cat.color),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationPermissionsExplanation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Android Notification Policy'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How My Reminder schedules alerts without internet:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            SizedBox(height: 10),
            Text(
              '1. Exact Alarms: Uses Android AlarmManager for precise timing when enabled.\n'
              '2. Battery Optimization: Exempting the app from aggressive battery killing helps on OEM phones (Xiaomi, Samsung, OnePlus).\n'
              '3. Boot Receiver: Re-creates schedules automatically when your device reboots.\n'
              '4. Privacy Guarantee: Zero internet permission means notifications are 100% generated locally.',
              style: TextStyle(fontSize: 12.5, height: 1.45),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Understand'),
          ),
        ],
      ),
    );
  }

  void _showLockAppConfirmation(BuildContext context, WidgetRef ref) {
    ConfirmationDialog.show(
      context,
      title: 'Lock App?',
      message: 'Are you sure you want to lock the app? You will need your PIN to unlock it.',
      confirmLabel: 'Lock Now',
      isDestructive: false,
    ).then((confirmed) {
      if (confirmed == true && context.mounted) {
        ref.read(authLockProvider.notifier).lockSession();
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.pinUnlock,
          (route) => false,
        );
      }
    });
  }

  void _handleExitApp(BuildContext context) {
    if (kIsWeb) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Exit App'),
          content: const Text(
            'My Reminder is 100% offline with zero cloud servers. All your reminders and settings are safely stored locally in your browser. You can safely close this browser tab.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else {
      ConfirmationDialog.show(
        context,
        title: 'Exit App?',
        message: 'Are you sure you want to close My Reminder? Your profile and tasks will remain saved.',
        confirmLabel: 'Exit',
        isDestructive: false,
      ).then((confirmed) {
        if (confirmed == true) {
          SystemNavigator.pop();
        }
      });
    }
  }

  void _showResetAppDialog(BuildContext context, WidgetRef ref) {
    ConfirmationDialog.show(
      context,
      title: 'Reset App & Erase Data?',
      message:
          'WARNING: This will permanently erase your local profile, security PIN, and all saved task reminders.\n\n'
          'This action is irreversible and cannot be undone. Are you sure you want to proceed?',
      confirmLabel: 'Erase All Data',
      isDestructive: true,
    ).then((confirmed) async {
      if (confirmed == true && context.mounted) {
        ref.read(profileProvider.notifier).resetProfile();
        ref.read(tasksProvider.notifier).clearAllTasks();
        ref.read(authLockProvider.notifier).resetSession();
        await PreferencesRepository.instance.clearAll();

        if (context.mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.onboarding,
            (route) => false,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notification Policy & Alarms
              const Text(
                'Notifications & Alarms',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
                      title: const Text('Android Notification Guide'),
                      subtitle: const Text(
                        'Learn how offline alarms, Doze mode & permissions work',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.info_outline_rounded),
                      onTap: () => _showNotificationPermissionsExplanation(context),
                    ),
                    const Divider(),
                    const ListTile(
                      leading: Icon(Icons.snooze_rounded, color: AppColors.primary),
                      title: Text('Default Snooze Duration'),
                      subtitle: Text('10 minutes (Configurable)', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Categories & Appearance
              const Text(
                'Categories & Personalization',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.category_outlined, color: AppColors.primary),
                      title: const Text('Manage Categories'),
                      subtitle: Text(
                        '${CategoryModel.defaults.length} built-in categories available',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showCategoriesSheet(context),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.dark_mode_outlined, color: AppColors.primary),
                      title: const Text('Theme Mode'),
                      subtitle: Text(
                        profile.themeMode == ThemeMode.system
                            ? 'System default'
                            : (profile.themeMode == ThemeMode.dark ? 'Dark' : 'Light'),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Session & Security Actions
              const Text(
                'App Lock & Session',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    if (profile.lockEnabled) ...[
                      ListTile(
                        leading: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
                        title: const Text('Lock App Now'),
                        subtitle: const Text('Locks session and returns to PIN screen', style: TextStyle(fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showLockAppConfirmation(context, ref),
                      ),
                    ] else ...[
                      ListTile(
                        leading: const Icon(Icons.shield_outlined, color: AppColors.primary),
                        title: const Text('Enable App Lock'),
                        subtitle: const Text('Setup 4 or 6 digit PIN for offline security', style: TextStyle(fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).pushNamed(AppRoutes.pinSetup),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.exit_to_app_rounded, color: AppColors.primary),
                        title: const Text('Exit App'),
                        subtitle: const Text('Close application without clearing data', style: TextStyle(fontSize: 12)),
                        onTap: () => _handleExitApp(context),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Data & Storage
              const Text(
                'Data Management',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.delete_sweep_outlined, color: AppColors.warning),
                      title: const Text('Clear All Tasks', style: TextStyle(color: AppColors.warning)),
                      subtitle: const Text('Deletes current task reminders in memory', style: TextStyle(fontSize: 12)),
                      onTap: () {
                        ConfirmationDialog.show(
                          context,
                          title: 'Clear All Tasks?',
                          message: 'Are you sure you want to delete all current tasks? This cannot be undone.',
                          confirmLabel: 'Clear Tasks',
                          isDestructive: true,
                        ).then((confirmed) {
                          if (confirmed == true) {
                            ref.read(tasksProvider.notifier).clearAllTasks();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('All tasks cleared')),
                              );
                            }
                          }
                        });
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.delete_forever_rounded, color: AppColors.error),
                      title: const Text('Reset App & Delete All Data', style: TextStyle(color: AppColors.error)),
                      subtitle: const Text('Permanently erase local profile, PIN, and restart setup flow', style: TextStyle(fontSize: 12)),
                      onTap: () => _showResetAppDialog(context, ref),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // About & App Version
              Center(
                child: Column(
                  children: [
                    Text(
                      '${AppConstants.appName} • ${AppConstants.appVersion}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMutedLight,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '100% Offline • No Account • Zero Tracking',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMutedLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

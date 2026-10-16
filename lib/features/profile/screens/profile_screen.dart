import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../state/auth_lock_provider.dart';
import '../../../state/profile_provider.dart';
import '../../../state/task_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showEditNameDialog(BuildContext context, WidgetRef ref, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Display Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter your name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(profileProvider.notifier).updateDisplayName(controller.text);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile name updated')),
                );
              }
            },
            child: const Text('Save'),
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
      title: 'Reset App & Delete Data?',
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

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.notifications_active_rounded, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppConstants.appName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text(AppConstants.appVersion, style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight)),
              ],
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConstants.appTagline,
              style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
            SizedBox(height: 12),
            Text(
              'A completely private, 100% offline personal task and reminder manager for Android.\n\n'
              '• No cloud servers or accounts\n'
              '• No internet permission required\n'
              '• Local storage & device notifications only\n'
              '• Salted & hashed offline PIN security',
              style: TextStyle(fontSize: 13, height: 1.45),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Profile Header Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Color(profile.accentColorValue).withValues(alpha: 0.15),
                        child: Icon(
                          _getAvatarIcon(profile.avatar),
                          size: 44,
                          color: Color(profile.accentColorValue),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            profile.displayName.isNotEmpty ? profile.displayName : 'My Reminder User',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () => _showEditNameDialog(context, ref, profile.displayName),
                            color: Color(profile.accentColorValue),
                            splashRadius: 18,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_outline_rounded, size: 12, color: AppColors.primary),
                            SizedBox(width: 4),
                            Text(
                              '100% Local Offline Account',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Logout / Lock Action Button
                      if (profile.lockEnabled) ...[
                        CustomButton(
                          text: 'Lock App',
                          icon: Icons.lock_outline_rounded,
                          height: 42,
                          isSecondary: true,
                          onPressed: () => _showLockAppConfirmation(context, ref),
                        ),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: 'Enable Lock',
                                icon: Icons.shield_outlined,
                                height: 42,
                                isSecondary: true,
                                onPressed: () {
                                  Navigator.of(context).pushNamed(AppRoutes.pinSetup);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CustomButton(
                                text: 'Exit App',
                                icon: Icons.exit_to_app_rounded,
                                height: 42,
                                isSecondary: true,
                                onPressed: () => _handleExitApp(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Security & PIN Section
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.shield_outlined, color: AppColors.primary),
                      title: const Text('App PIN Lock'),
                      subtitle: Text(
                        profile.lockEnabled ? 'Protected with secure hashed PIN' : 'Disabled (No PIN required)',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Switch(
                        value: profile.lockEnabled,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) {
                          if (val) {
                            Navigator.of(context).pushNamed(AppRoutes.pinSetup);
                          } else {
                            ref.read(profileProvider.notifier).setLockEnabled(false);
                            PreferencesRepository.instance.setPinEnabled(false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('App lock disabled')),
                            );
                          }
                        },
                      ),
                    ),
                    if (profile.lockEnabled) ...[
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.password_rounded, color: AppColors.primary),
                        title: const Text('Change PIN'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.pinSetup);
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Theme & Appearance
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.palette_outlined, color: AppColors.primary),
                      title: const Text('Appearance & Theme'),
                      subtitle: Text(
                        _getThemeName(profile.themeMode),
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: DropdownButton<ThemeMode>(
                        value: profile.themeMode,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                          DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                          DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                        ],
                        onChanged: (mode) {
                          if (mode != null) {
                            ref.read(profileProvider.notifier).setThemeMode(mode);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Preferences & Tools
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.settings_outlined, color: AppColors.primary),
                      title: const Text('Settings & Permissions'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.settings),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.backup_outlined, color: AppColors.primary),
                      title: const Text('Backup, Export & Restore'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.backup),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                      title: const Text('About My Reminder'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showAboutDialog(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Reset App / Delete Local Data Button
              Card(
                color: Colors.red.withValues(alpha: 0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.red.withValues(alpha: 0.2)),
                ),
                child: ListTile(
                  leading: const Icon(Icons.delete_forever_rounded, color: AppColors.error),
                  title: const Text(
                    'Reset App & Delete Data',
                    style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: const Text(
                    'Erase profile, PIN, and reset app to initial setup',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.error),
                  onTap: () => _showResetAppDialog(context, ref),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'Follow System';
    }
  }

  IconData _getAvatarIcon(String avatarKey) {
    switch (avatarKey) {
      case 'avatar_2':
        return Icons.sentiment_satisfied_alt_rounded;
      case 'avatar_3':
        return Icons.face_rounded;
      case 'avatar_4':
        return Icons.tag_faces_rounded;
      case 'avatar_1':
      default:
        return Icons.person_rounded;
    }
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../state/profile_provider.dart';
import '../../../state/task_provider.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  String? _lastExportJson;

  void _generateExportPreview() {
    final profile = ref.read(profileProvider);
    final tasks = ref.read(tasksProvider);

    final exportData = {
      'app': AppConstants.appName,
      'schema_version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'profile': {
        'display_name': profile.displayName,
        'avatar': profile.avatar,
        // Notice: NEVER include PIN or biometrics in backup!
      },
      'tasks_count': tasks.length,
      'tasks': tasks
          .map((t) => {
                'id': t.id,
                'title': t.title,
                'description': t.description,
                'category_id': t.categoryId,
                'priority': t.priority.name,
                'scheduled_at': t.scheduledAt.toIso8601String(),
                'repeat_type': t.repeatType.name,
                'is_completed': t.isCompleted,
              })
          .toList(),
    };

    const encoder = JsonEncoder.withIndent('  ');
    setState(() {
      _lastExportJson = encoder.convert(exportData);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup JSON generated successfully (Phase 1 preview)')),
    );
  }

  void _simulateRestore() {
    ConfirmationDialog.show(
      context,
      title: 'Restore Backup File?',
      message:
          'This will import backup tasks into your local task list. (In Phase 6, Android file picker will allow choosing a .json file directly from storage).',
      confirmLabel: 'Simulate Restore',
    ).then((confirmed) {
      if (confirmed == true && mounted) {
        ref.read(tasksProvider.notifier).resetToMockData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tasks restored from backup file successfully!')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Restore'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Offline Privacy Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, color: AppColors.primary, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '100% Offline Backups',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Your data is never uploaded to the cloud. You control your backup files on your device.',
                            style: TextStyle(fontSize: 12, color: AppColors.onPrimaryContainer),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Export Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.file_upload_outlined, color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Export My Reminder Data',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Create a JSON backup file',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Current backup includes ${tasks.length} tasks, categories, and preferences. PIN credentials are never included.',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondaryLight),
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: 'Generate Export File',
                        icon: Icons.download_rounded,
                        onPressed: _generateExportPreview,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Import / Restore Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.priorityLowBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.file_download_outlined, color: AppColors.success),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Restore from Backup',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Load tasks from a previous JSON export',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Select a backup JSON file saved on your phone storage to restore your reminders.',
                        style: TextStyle(fontSize: 12.5, color: AppColors.textSecondaryLight),
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: 'Import Backup File',
                        icon: Icons.restore_rounded,
                        isOutlined: true,
                        onPressed: _simulateRestore,
                      ),
                    ],
                  ),
                ),
              ),

              // Export Preview JSON view (if generated)
              if (_lastExportJson != null) ...[
                const SizedBox(height: 20),
                const Text(
                  'Export JSON Preview (Schema v1)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorderLight),
                  ),
                  child: SelectableText(
                    _lastExportJson!,
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

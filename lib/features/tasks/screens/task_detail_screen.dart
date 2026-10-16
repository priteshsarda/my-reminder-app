import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/task_model.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/notification_preview_dialog.dart';
import '../../../shared/widgets/priority_badge.dart';
import '../../../state/task_provider.dart';

class TaskDetailScreen extends ConsumerWidget {
  final TaskModel task;

  const TaskDetailScreen({
    super.key,
    required this.task,
  });

  void _showSnoozeOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Snooze Reminder',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(Icons.timer_outlined, color: AppColors.primary),
                title: const Text('10 Minutes'),
                onTap: () {
                  ref.read(tasksProvider.notifier).snoozeTask(task.id, const Duration(minutes: 10));
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Snoozed for 10 minutes')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.timer_outlined, color: AppColors.primary),
                title: const Text('30 Minutes'),
                onTap: () {
                  ref.read(tasksProvider.notifier).snoozeTask(task.id, const Duration(minutes: 30));
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Snoozed for 30 minutes')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.timer_outlined, color: AppColors.primary),
                title: const Text('1 Hour'),
                onTap: () {
                  ref.read(tasksProvider.notifier).snoozeTask(task.id, const Duration(hours: 1));
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Snoozed for 1 hour')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.wb_sunny_outlined, color: AppColors.primary),
                title: const Text('Tomorrow Morning (9:00 AM)'),
                onTap: () {
                  ref.read(tasksProvider.notifier).snoozeTask(task.id, const Duration(days: 1));
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Snoozed until tomorrow')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    ConfirmationDialog.show(
      context,
      title: 'Delete Task?',
      message: task.repeatType != TaskRepeatType.never
          ? 'This is a recurring task. In Phase 1, deleting removes the mock task series.'
          : 'Are you sure you want to delete "${task.title}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    ).then((confirmed) {
      if (confirmed == true && context.mounted) {
        ref.read(tasksProvider.notifier).deleteTask(task.id);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    // Find up-to-date instance or fallback to initial
    final currentTask = tasks.firstWhere(
      (t) => t.id == task.id,
      orElse: () => task,
    );

    final category = CategoryModel.getById(currentTask.categoryId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Task',
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.taskForm,
                arguments: currentTask,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded),
            tooltip: 'Duplicate Task',
            onPressed: () {
              ref.read(tasksProvider.notifier).duplicateTask(currentTask.id);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Task duplicated')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            tooltip: 'Delete Task',
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: category.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(category.icon, size: 14, color: category.color),
                                const SizedBox(width: 6),
                                Text(
                                  category.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: category.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PriorityBadge(priority: currentTask.priority),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        currentTask.title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          decoration: currentTask.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (currentTask.description != null && currentTask.description!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          currentTask.description!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondaryLight,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Timing Information Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        context,
                        icon: Icons.calendar_month_rounded,
                        label: 'Scheduled For',
                        value: DateFormatter.formatDateTime(currentTask.scheduledAt),
                        isHighlight: currentTask.isOverdue,
                      ),
                      const Divider(height: 24),
                      _buildInfoRow(
                        context,
                        icon: Icons.repeat_rounded,
                        label: 'Recurrence',
                        value: _getRepeatLabel(currentTask.repeatType),
                      ),
                      const Divider(height: 24),
                      _buildInfoRow(
                        context,
                        icon: Icons.notifications_none_rounded,
                        label: 'Notification Alert',
                        value: currentTask.notificationEnabled
                            ? (currentTask.reminderOffsetMinutes == 0
                                ? 'At time of reminder'
                                : '${currentTask.reminderOffsetMinutes} min before')
                            : 'Disabled',
                      ),
                      if (currentTask.snoozedUntil != null) ...[
                        const Divider(height: 24),
                        _buildInfoRow(
                          context,
                          icon: Icons.snooze_rounded,
                          label: 'Active Snooze',
                          value: 'Until ${DateFormatter.formatDateTime(currentTask.snoozedUntil!)}',
                          isHighlight: true,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Simulation Preview Button
              OutlinedButton.icon(
                onPressed: () {
                  NotificationPreviewDialog.show(
                    context,
                    task: currentTask,
                    onDone: () => ref.read(tasksProvider.notifier).toggleTaskComplete(currentTask.id),
                    onSnooze: (dur) => ref.read(tasksProvider.notifier).snoozeTask(currentTask.id, dur),
                  );
                },
                icon: const Icon(Icons.preview_rounded, size: 18),
                label: const Text('Preview Reminder Notification Popup'),
              ),
              const SizedBox(height: 24),

              // Action Buttons: Mark Done & Snooze
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: CustomButton(
                      text: currentTask.isCompleted ? 'Mark Incomplete' : 'Mark Done',
                      icon: currentTask.isCompleted ? Icons.undo_rounded : Icons.check_circle_outline_rounded,
                      isSecondary: currentTask.isCompleted,
                      onPressed: () {
                        ref.read(tasksProvider.notifier).toggleTaskComplete(currentTask.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(currentTask.isCompleted
                                ? 'Task marked as pending'
                                : 'Task marked as completed!'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      text: 'Snooze',
                      icon: Icons.snooze_rounded,
                      isOutlined: true,
                      onPressed: () => _showSnoozeOptions(context, ref),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isHighlight = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: isHighlight ? AppColors.priorityHigh : AppColors.primary),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isHighlight ? AppColors.priorityHigh : null,
          ),
        ),
      ],
    );
  }

  String _getRepeatLabel(TaskRepeatType type) {
    switch (type) {
      case TaskRepeatType.daily:
        return 'Daily';
      case TaskRepeatType.weekly:
        return 'Weekly';
      case TaskRepeatType.monthly:
        return 'Monthly';
      case TaskRepeatType.yearly:
        return 'Yearly';
      case TaskRepeatType.never:
        return 'Never (One-time)';
    }
  }
}

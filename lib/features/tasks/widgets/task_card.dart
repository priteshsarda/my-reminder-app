import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/task_model.dart';
import '../../../shared/widgets/priority_badge.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final ValueChanged<bool?> onToggleComplete;
  final VoidCallback? onMoreOptions;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleComplete,
    this.onMoreOptions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final category = CategoryModel.getById(task.categoryId);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Checkbox with custom round styling
              Transform.scale(
                scale: 1.15,
                child: Checkbox(
                  value: task.isCompleted,
                  onChanged: onToggleComplete,
                ),
              ),
              const SizedBox(width: 8),

              // Category Icon Badge
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  category.icon,
                  size: 20,
                  color: category.color,
                ),
              ),
              const SizedBox(width: 12),

              // Title and details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isCompleted
                                  ? (isDark
                                      ? AppColors.textMutedDark
                                      : AppColors.textMutedLight)
                                  : (isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (task.isMock)
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Mock',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 13,
                          color: task.isOverdue
                              ? AppColors.priorityHigh
                              : (isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textSecondaryLight),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${DateFormatter.getRelativeDateLabel(task.scheduledAt)}, ${DateFormatter.formatTime(task.scheduledAt)}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: task.isOverdue
                                ? AppColors.priorityHigh
                                : (isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textSecondaryLight),
                          ),
                        ),
                        if (task.repeatType != TaskRepeatType.never) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.repeat_rounded,
                            size: 13,
                            color: AppColors.primaryLight,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            _getRepeatLabel(task.repeatType),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        PriorityBadge(
                          priority: task.priority,
                          compact: true,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          category.name,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.textMutedDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (onMoreOptions != null)
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, size: 18),
                  onPressed: onMoreOptions,
                  color: isDark
                      ? AppColors.textMutedDark
                      : AppColors.textMutedLight,
                  splashRadius: 20,
                ),
            ],
          ),
        ),
      ),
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
        return '';
    }
  }
}

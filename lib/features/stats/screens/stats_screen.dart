import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/category_model.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../state/task_provider.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTasks = ref.watch(tasksProvider);
    final completedTasks = ref.watch(completedTasksProvider);
    final pendingTasks = ref.watch(pendingTasksProvider);
    final overdueTasks = ref.watch(overdueTasksProvider);

    final totalCount = allTasks.length;
    final completedCount = completedTasks.length;
    final completionRate = totalCount == 0 ? 0.0 : (completedCount / totalCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stats & History'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overall Progress Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.lavenderCardGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Completion Progress',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${(completionRate * 100).toInt()}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: completionRate,
                        minHeight: 10,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '$completedCount of $totalCount total tasks completed',
                      style: const TextStyle(
                        color: Color(0xFFE9E5FF),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Metrics Row
              Row(
                children: [
                  _buildMetricBox(
                    label: 'Completed',
                    value: '$completedCount',
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.success,
                    bgColor: AppColors.priorityLowBg,
                  ),
                  const SizedBox(width: 12),
                  _buildMetricBox(
                    label: 'Pending',
                    value: '${pendingTasks.length}',
                    icon: Icons.pending_actions_rounded,
                    color: AppColors.warning,
                    bgColor: AppColors.priorityMediumBg,
                  ),
                  const SizedBox(width: 12),
                  _buildMetricBox(
                    label: 'Overdue',
                    value: '${overdueTasks.length}',
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.error,
                    bgColor: AppColors.priorityHighBg,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Category Breakdown
              const Text(
                'Tasks by Category',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: CategoryModel.defaults.take(5).map((cat) {
                      final count = allTasks.where((t) => t.categoryId == cat.id).length;
                      final ratio = totalCount == 0 ? 0.0 : count / totalCount;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(cat.icon, size: 18, color: cat.color),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 80,
                              child: Text(
                                cat.name,
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6,
                                  backgroundColor: AppColors.surfaceVariantLight,
                                  valueColor: AlwaysStoppedAnimation<Color>(cat.color),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '$count',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Recent Completed History
              const Text(
                'Recently Completed',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              if (completedTasks.isEmpty)
                const EmptyStateView(
                  icon: Icons.history_rounded,
                  title: 'No completed tasks yet',
                  message: 'Mark tasks as done from your Dashboard to see them in history.',
                )
              else
                ...completedTasks.take(5).map((task) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                        size: 20,
                      ),
                      title: Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      subtitle: Text(
                        'Completed on ${DateFormatter.formatShortDate(task.completedAt ?? task.scheduledAt)}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.taskDetail,
                          arguments: task,
                        );
                      },
                    ),
                  );
                }),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricBox({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

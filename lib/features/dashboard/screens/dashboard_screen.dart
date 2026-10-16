import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/task_model.dart';
import '../../../shared/widgets/category_chip.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/notification_preview_dialog.dart';
import '../../../state/profile_provider.dart';
import '../../../state/task_provider.dart';
import '../../tasks/widgets/task_card.dart';
import '../widgets/greeting_header.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final VoidCallback onNavigateToTasks;
  final VoidCallback onNavigateToCalendar;

  const DashboardScreen({
    super.key,
    required this.onNavigateToTasks,
    required this.onNavigateToCalendar,
  });

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String? _selectedCategoryId;

  void _showNotificationPreview(TaskModel task) {
    NotificationPreviewDialog.show(
      context,
      task: task,
      onDone: () {
        ref.read(tasksProvider.notifier).toggleTaskComplete(task.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Completed "${task.title}"')),
        );
      },
      onSnooze: (duration) {
        ref.read(tasksProvider.notifier).snoozeTask(task.id, duration);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Snoozed for ${duration.inMinutes} minutes')),
        );
      },
    );
  }

  void _showPhaseInfoDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Phase 1 Foundation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Text(
          'You are currently viewing Phase 1 (Foundation & UI).\n\n'
          '• 100% Offline with zero internet tracking\n'
          '• All screens and navigation are interactive\n'
          '• Tasks displayed are clearly labeled demo mocks\n'
          '• SQLite persistence is scheduled for Phase 2\n'
          '• Native Android alarms & exact notifications are scheduled for Phase 4',
          style: TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got It'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final tasks = ref.watch(tasksProvider);
    final todayTasks = ref.watch(todayTasksProvider);
    final pendingTasks = ref.watch(pendingTasksProvider);
    final completedTasks = ref.watch(completedTasksProvider);
    final upcomingTasks = ref.watch(upcomingTasksProvider);

    final filteredTasks = tasks.where((t) {
      if (_selectedCategoryId != null && t.categoryId != _selectedCategoryId) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Mock refresh
            await Future.delayed(const Duration(milliseconds: 300));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting & Action Bar
                GreetingHeader(
                  userName: profile.displayName,
                  onNotificationTap: () {
                    if (tasks.isNotEmpty) {
                      _showNotificationPreview(tasks.first);
                    }
                  },
                  onSettingsTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.settings);
                  },
                ),
                const SizedBox(height: 14),

                // Phase 1 Demo Banner
                InkWell(
                  onTap: _showPhaseInfoDialog,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryContainer,
                          AppColors.primaryContainer.withValues(alpha: 0.6),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryLight.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Phase 1: Foundation UI with interactive mock tasks. Tap for info.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.onPrimaryContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Summary Cards Grid (2x2)
                Row(
                  children: [
                    SummaryCard(
                      title: 'Today',
                      count: todayTasks.length,
                      icon: Icons.today_rounded,
                      accentColor: AppColors.primary,
                      bgColor: AppColors.primaryContainer,
                      onTap: widget.onNavigateToCalendar,
                    ),
                    const SizedBox(width: 12),
                    SummaryCard(
                      title: 'Pending',
                      count: pendingTasks.length,
                      icon: Icons.hourglass_top_rounded,
                      accentColor: AppColors.warning,
                      bgColor: AppColors.priorityMediumBg,
                      onTap: widget.onNavigateToTasks,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SummaryCard(
                      title: 'Completed',
                      count: completedTasks.length,
                      icon: Icons.check_circle_outline_rounded,
                      accentColor: AppColors.success,
                      bgColor: AppColors.priorityLowBg,
                      onTap: widget.onNavigateToTasks,
                    ),
                    const SizedBox(width: 12),
                    SummaryCard(
                      title: 'Upcoming',
                      count: upcomingTasks.length,
                      icon: Icons.upcoming_rounded,
                      accentColor: AppColors.info,
                      bgColor: const Color(0xFFE8F4FD),
                      onTap: widget.onNavigateToCalendar,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Category Filter Pills
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Categories',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_selectedCategoryId != null)
                      TextButton(
                        onPressed: () => setState(() => _selectedCategoryId = null),
                        child: const Text('Clear', style: TextStyle(fontSize: 12)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      CategoryChip(
                        category: const CategoryModel(
                          id: 'all',
                          name: 'All',
                          icon: Icons.grid_view_rounded,
                          color: AppColors.primary,
                        ),
                        isSelected: _selectedCategoryId == null,
                        onTap: () => setState(() => _selectedCategoryId = null),
                      ),
                      const SizedBox(width: 8),
                      ...CategoryModel.defaults.take(6).map((cat) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChip(
                            category: cat,
                            isSelected: _selectedCategoryId == cat.id,
                            onTap: () {
                              setState(() {
                                _selectedCategoryId =
                                    _selectedCategoryId == cat.id ? null : cat.id;
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Upcoming Tasks Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent & Upcoming Tasks',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onNavigateToTasks,
                      child: const Row(
                        children: [
                          Text('View All', style: TextStyle(fontSize: 13)),
                          SizedBox(width: 2),
                          Icon(Icons.chevron_right_rounded, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Task cards list
                if (filteredTasks.isEmpty)
                  const EmptyStateView(
                    icon: Icons.task_alt_rounded,
                    title: 'No tasks found',
                    message: 'No tasks match the selected filter category.',
                  )
                else
                  ...filteredTasks.map((task) {
                    return TaskCard(
                      task: task,
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.taskDetail,
                          arguments: task,
                        );
                      },
                      onToggleComplete: (val) {
                        ref.read(tasksProvider.notifier).toggleTaskComplete(task.id);
                      },
                      onMoreOptions: () => _showNotificationPreview(task),
                    );
                  }),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

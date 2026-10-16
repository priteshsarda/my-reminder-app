import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/task_model.dart';
import '../../../shared/widgets/category_chip.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../state/task_provider.dart';
import '../widgets/task_card.dart';

enum TaskSortOption { time, priority, category }

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  TaskSortOption _sortOption = TaskSortOption.time;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showSortDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sort Tasks By',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(Icons.access_time_rounded),
                title: const Text('Due Date & Time'),
                trailing: _sortOption == TaskSortOption.time
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => _sortOption = TaskSortOption.time);
                  Navigator.of(ctx).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Priority (High to Low)'),
                trailing: _sortOption == TaskSortOption.priority
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => _sortOption = TaskSortOption.priority);
                  Navigator.of(ctx).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.category_outlined),
                title: const Text('Category'),
                trailing: _sortOption == TaskSortOption.category
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => _sortOption = TaskSortOption.category);
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(TaskModel task) {
    ConfirmationDialog.show(
      context,
      title: 'Delete Task',
      message: 'Are you sure you want to delete "${task.title}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    ).then((confirmed) {
      if (confirmed == true && mounted) {
        ref.read(tasksProvider.notifier).deleteTask(task.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
        );
      }
    });
  }

  List<TaskModel> _filterAndSort(List<TaskModel> rawList) {
    var result = rawList.where((task) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesTitle = task.title.toLowerCase().contains(query);
        final matchesDesc =
            task.description?.toLowerCase().contains(query) ?? false;
        if (!matchesTitle && !matchesDesc) return false;
      }
      if (_selectedCategory != null && task.categoryId != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    switch (_sortOption) {
      case TaskSortOption.time:
        result.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        break;
      case TaskSortOption.priority:
        result.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case TaskSortOption.category:
        result.sort((a, b) => a.categoryId.compareTo(b.categoryId));
        break;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final allTasks = ref.watch(tasksProvider);
    final pendingTasks = ref.watch(pendingTasksProvider);
    final completedTasks = ref.watch(completedTasksProvider);
    final overdueTasks = ref.watch(overdueTasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            tooltip: 'Sort Options',
            onPressed: _showSortDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextFormField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search tasks by title or note...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),

            // Category Filter Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  CategoryChip(
                    category: const CategoryModel(
                      id: 'all',
                      name: 'All',
                      icon: Icons.grid_view_rounded,
                      color: AppColors.primary,
                    ),
                    isSelected: _selectedCategory == null,
                    onTap: () => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: 8),
                  ...CategoryModel.defaults.take(7).map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: CategoryChip(
                        category: cat,
                        isSelected: _selectedCategory == cat.id,
                        onTap: () {
                          setState(() {
                            _selectedCategory =
                                _selectedCategory == cat.id ? null : cat.id;
                          });
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 6),

            // Tab Bar
            TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondaryLight,
              tabs: [
                Tab(text: 'All (${allTasks.length})'),
                Tab(text: 'Pending (${pendingTasks.length})'),
                Tab(text: 'Done (${completedTasks.length})'),
                Tab(text: 'Overdue (${overdueTasks.length})'),
              ],
            ),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTaskList(_filterAndSort(allTasks), 'No tasks found'),
                  _buildTaskList(_filterAndSort(pendingTasks), 'No pending tasks'),
                  _buildTaskList(_filterAndSort(completedTasks), 'No completed tasks yet'),
                  _buildTaskList(_filterAndSort(overdueTasks), 'No overdue tasks'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList(List<TaskModel> list, String emptyTitle) {
    if (list.isEmpty) {
      return EmptyStateView(
        icon: Icons.checklist_rounded,
        title: emptyTitle,
        message: 'Try adjusting your search query or filter category.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final task = list[index];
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
          onMoreOptions: () => _confirmDelete(task),
        );
      },
    );
  }
}

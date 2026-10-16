import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/mock/mock_data.dart';
import '../data/models/task_model.dart';

class TaskNotifier extends Notifier<List<TaskModel>> {
  @override
  List<TaskModel> build() {
    return MockData.getInitialMockTasks();
  }

  void toggleTaskComplete(String taskId) {
    state = [
      for (final task in state)
        if (task.id == taskId)
          task.copyWith(
            isCompleted: !task.isCompleted,
            completedAt: !task.isCompleted ? DateTime.now() : null,
            updatedAt: DateTime.now(),
          )
        else
          task,
    ];
  }

  void addTask(TaskModel newTask) {
    state = [newTask, ...state];
  }

  void updateTask(TaskModel updatedTask) {
    state = [
      for (final task in state)
        if (task.id == updatedTask.id) updatedTask else task,
    ];
  }

  void deleteTask(String taskId) {
    state = state.where((task) => task.id != taskId).toList();
  }

  void duplicateTask(String taskId) {
    final original = state.firstWhere((t) => t.id == taskId);
    final copy = original.copyWith(
      id: const Uuid().v4(),
      title: '${original.title} (Copy)',
      isCompleted: false,
      completedAt: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    addTask(copy);
  }

  void snoozeTask(String taskId, Duration duration) {
    state = [
      for (final task in state)
        if (task.id == taskId)
          task.copyWith(
            snoozedUntil: DateTime.now().add(duration),
            updatedAt: DateTime.now(),
          )
        else
          task,
    ];
  }

  void resetToMockData() {
    state = MockData.getInitialMockTasks();
  }

  void clearAllTasks() {
    state = [];
  }
}

final tasksProvider = NotifierProvider<TaskNotifier, List<TaskModel>>(() {
  return TaskNotifier();
});

// Derived Providers
final todayTasksProvider = Provider<List<TaskModel>>((ref) {
  final tasks = ref.watch(tasksProvider);
  final now = DateTime.now();
  return tasks.where((t) {
    final d = t.scheduledAt;
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }).toList();
});

final pendingTasksProvider = Provider<List<TaskModel>>((ref) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((t) => !t.isCompleted).toList();
});

final completedTasksProvider = Provider<List<TaskModel>>((ref) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((t) => t.isCompleted).toList();
});

final overdueTasksProvider = Provider<List<TaskModel>>((ref) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((t) => t.isOverdue).toList();
});

final upcomingTasksProvider = Provider<List<TaskModel>>((ref) {
  final tasks = ref.watch(tasksProvider);
  final now = DateTime.now();
  final list = tasks.where((t) => !t.isCompleted && t.scheduledAt.isAfter(now)).toList();
  list.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  return list;
});

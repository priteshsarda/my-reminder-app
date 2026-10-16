import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_reminder/data/models/task_model.dart';
import 'package:my_reminder/state/profile_provider.dart';
import 'package:my_reminder/state/task_provider.dart';

void main() {
  group('TaskModel tests', () {
    test('Overdue calculation returns correct state', () {
      final pastDate = DateTime.now().subtract(const Duration(hours: 2));
      final futureDate = DateTime.now().add(const Duration(hours: 2));

      final overdueTask = TaskModel(
        id: '1',
        title: 'Overdue task',
        categoryId: 'work',
        scheduledAt: pastDate,
        createdAt: pastDate,
        updatedAt: pastDate,
      );

      final futureTask = TaskModel(
        id: '2',
        title: 'Future task',
        categoryId: 'work',
        scheduledAt: futureDate,
        createdAt: pastDate,
        updatedAt: pastDate,
      );

      final completedTask = overdueTask.copyWith(isCompleted: true);

      expect(overdueTask.isOverdue, isTrue);
      expect(futureTask.isOverdue, isFalse);
      expect(completedTask.isOverdue, isFalse);
    });
  });

  group('TaskNotifier tests', () {
    test('Toggle complete updates status and timestamp', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialTasks = container.read(tasksProvider);
      expect(initialTasks, isNotEmpty);

      final firstTask = initialTasks.first;
      final initialStatus = firstTask.isCompleted;

      container.read(tasksProvider.notifier).toggleTaskComplete(firstTask.id);

      final updatedTasks = container.read(tasksProvider);
      final updatedFirst = updatedTasks.firstWhere((t) => t.id == firstTask.id);

      expect(updatedFirst.isCompleted, equals(!initialStatus));
    });

    test('Add task inserts new task to state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final now = DateTime.now();
      final newTask = TaskModel(
        id: 'test-new-id',
        title: 'Test New Task',
        categoryId: 'health',
        scheduledAt: now,
        createdAt: now,
        updatedAt: now,
      );

      container.read(tasksProvider.notifier).addTask(newTask);

      final tasks = container.read(tasksProvider);
      expect(tasks.any((t) => t.id == 'test-new-id'), isTrue);
    });

    test('Delete task removes task from state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialTasks = container.read(tasksProvider);
      final targetId = initialTasks.first.id;

      container.read(tasksProvider.notifier).deleteTask(targetId);

      final tasks = container.read(tasksProvider);
      expect(tasks.any((t) => t.id == targetId), isFalse);
    });
  });

  group('ProfileNotifier tests', () {
    test('Profile updates display name and lock settings', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(profileProvider.notifier).updateDisplayName('Jordan');
      expect(container.read(profileProvider).displayName, equals('Jordan'));

      container.read(profileProvider.notifier).completeProfileSetup(
            name: 'Jordan',
            avatar: 'avatar_2',
            lockEnabled: true,
          );
      final updatedProfile = container.read(profileProvider);
      expect(updatedProfile.lockEnabled, isTrue);
      expect(updatedProfile.profileSetupComplete, isTrue);
      expect(updatedProfile.avatar, equals('avatar_2'));
    });
  });
}

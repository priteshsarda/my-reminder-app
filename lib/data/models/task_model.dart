enum TaskPriority { low, medium, high }

enum TaskRepeatType { never, daily, weekly, monthly, yearly }

class TaskModel {
  final String id;
  final String title;
  final String? description;
  final String categoryId;
  final TaskPriority priority;
  final DateTime scheduledAt;
  final TaskRepeatType repeatType;
  final int reminderOffsetMinutes; // 0 = at time, 10, 30, 60
  final bool notificationEnabled;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime? snoozedUntil;
  final bool isMock;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.categoryId,
    this.priority = TaskPriority.medium,
    required this.scheduledAt,
    this.repeatType = TaskRepeatType.never,
    this.reminderOffsetMinutes = 0,
    this.notificationEnabled = true,
    this.isCompleted = false,
    this.completedAt,
    this.snoozedUntil,
    this.isMock = true,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isOverdue {
    if (isCompleted) return false;
    final target = snoozedUntil ?? scheduledAt;
    return target.isBefore(DateTime.now());
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? categoryId,
    TaskPriority? priority,
    DateTime? scheduledAt,
    TaskRepeatType? repeatType,
    int? reminderOffsetMinutes,
    bool? notificationEnabled,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? snoozedUntil,
    bool? isMock,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      priority: priority ?? this.priority,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      repeatType: repeatType ?? this.repeatType,
      reminderOffsetMinutes:
          reminderOffsetMinutes ?? this.reminderOffsetMinutes,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      isMock: isMock ?? this.isMock,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

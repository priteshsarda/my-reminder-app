import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/task_model.dart';
import '../../../shared/widgets/category_chip.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/priority_badge.dart';
import '../../../state/task_provider.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final TaskModel? initialTask;

  const TaskFormScreen({
    super.key,
    this.initialTask,
  });

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;

  late String _categoryId;
  late TaskPriority _priority;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late TaskRepeatType _repeatType;
  late int _reminderOffsetMinutes;
  late bool _notificationEnabled;

  bool get isEditing => widget.initialTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.initialTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descController = TextEditingController(text: task?.description ?? '');

    _categoryId = task?.categoryId ?? 'work';
    _priority = task?.priority ?? TaskPriority.medium;

    final initialDateTime = task?.scheduledAt ?? DateTime.now().add(const Duration(hours: 1));
    _selectedDate = DateTime(initialDateTime.year, initialDateTime.month, initialDateTime.day);
    _selectedTime = TimeOfDay(hour: initialDateTime.hour, minute: initialDateTime.minute);

    _repeatType = task?.repeatType ?? TaskRepeatType.never;
    _reminderOffsetMinutes = task?.reminderOffsetMinutes ?? 0;
    _notificationEnabled = task?.notificationEnabled ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;

    final scheduledDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final now = DateTime.now();
    final taskNotifier = ref.read(tasksProvider.notifier);

    if (isEditing) {
      final updated = widget.initialTask!.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        categoryId: _categoryId,
        priority: _priority,
        scheduledAt: scheduledDateTime,
        repeatType: _repeatType,
        reminderOffsetMinutes: _reminderOffsetMinutes,
        notificationEnabled: _notificationEnabled,
        updatedAt: now,
      );
      taskNotifier.updateTask(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task updated successfully')),
      );
    } else {
      final newTask = TaskModel(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        categoryId: _categoryId,
        priority: _priority,
        scheduledAt: scheduledDateTime,
        repeatType: _repeatType,
        reminderOffsetMinutes: _reminderOffsetMinutes,
        notificationEnabled: _notificationEnabled,
        isCompleted: false,
        isMock: true,
        createdAt: now,
        updatedAt: now,
      );
      taskNotifier.addTask(newTask);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New task created')),
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'New Reminder'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Field
                CustomTextField(
                  label: 'Task Title *',
                  hintText: 'What do you need to do?',
                  controller: _titleController,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter a task title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                // Description Field
                CustomTextField(
                  label: 'Description / Notes (Optional)',
                  hintText: 'Add details, notes, or checklist items...',
                  controller: _descController,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),

                // Category Selection
                const Text(
                  'Category',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CategoryModel.defaults.map((cat) {
                    return CategoryChip(
                      category: cat,
                      isSelected: _categoryId == cat.id,
                      onTap: () => setState(() => _categoryId = cat.id),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // Priority Selection
                const Text(
                  'Priority',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: TaskPriority.values.map((p) {
                    final isSelected = _priority == p;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          onTap: () => setState(() => _priority = p),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.cardBorderLight,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Center(
                              child: PriorityBadge(priority: p),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // Schedule Date & Time Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Due Date',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardTheme.color,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.cardBorderLight),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateFormatter.formatShortDate(_selectedDate),
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Due Time',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: _pickTime,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardTheme.color,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.cardBorderLight),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time_rounded, size: 16, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedTime.format(context),
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Repeat Dropdown
                const Text(
                  'Repeat Interval',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<TaskRepeatType>(
                  initialValue: _repeatType,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.repeat_rounded, size: 20, color: AppColors.primaryLight),
                  ),
                  items: const [
                    DropdownMenuItem(value: TaskRepeatType.never, child: Text('Never (One-time task)')),
                    DropdownMenuItem(value: TaskRepeatType.daily, child: Text('Daily (Every day)')),
                    DropdownMenuItem(value: TaskRepeatType.weekly, child: Text('Weekly (Every week)')),
                    DropdownMenuItem(value: TaskRepeatType.monthly, child: Text('Monthly (Every month)')),
                    DropdownMenuItem(value: TaskRepeatType.yearly, child: Text('Yearly (Every year)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _repeatType = val);
                  },
                ),
                const SizedBox(height: 20),

                // Advance Reminder Offset
                const Text(
                  'Reminder Notification Timing',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  initialValue: _reminderOffsetMinutes,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.alarm_rounded, size: 20, color: AppColors.primaryLight),
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('At time of event')),
                    DropdownMenuItem(value: 10, child: Text('10 minutes before')),
                    DropdownMenuItem(value: 30, child: Text('30 minutes before')),
                    DropdownMenuItem(value: 60, child: Text('1 hour before')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _reminderOffsetMinutes = val);
                  },
                ),
                const SizedBox(height: 20),

                // Enable Notification Switch
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.notifications_active_outlined, color: AppColors.primary, size: 20),
                            SizedBox(width: 12),
                            Text('Device Notification', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        Switch(
                          value: _notificationEnabled,
                          onChanged: (val) => setState(() => _notificationEnabled = val),
                          activeThumbColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Save Button
                CustomButton(
                  text: isEditing ? 'Save Changes' : 'Create Task',
                  onPressed: _onSave,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

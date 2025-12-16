import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/study_task_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/task_service.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _selectedDueDate;
  int _selectedDuration = 30;

  final DateFormat _listDateFormat = DateFormat('dd MMM yyyy');
  final DateFormat _dialogDateFormat = DateFormat('EEE, MMM d, yyyy');

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showFeedbackSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showAddTaskDialog() async {
    _titleController.clear();
    _descriptionController.clear();
    _selectedDueDate = DateTime.now().add(const Duration(days: 1));
    _selectedDuration = 30;
    final theme = Theme.of(context);

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusLarge)),
          title: const Text('Add New Study Task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: _titleController,
                  label: 'Task Title',
                  icon: Icons.title,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppConstants.mediumSpacing),
                CustomTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  icon: Icons.description_outlined,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                ),
                const SizedBox(height: AppConstants.mediumSpacing),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.calendar_today_outlined, color: theme.colorScheme.primary),
                  title: const Text('Due Date'),
                  subtitle: Text(_selectedDueDate != null
                      ? _dialogDateFormat.format(_selectedDueDate!)
                      : 'Select date'),
                  trailing: const Icon(Icons.edit_calendar_outlined),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDueDate ?? DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() => _selectedDueDate = date);
                    }
                  },
                ),
                const SizedBox(height: AppConstants.mediumSpacing),
                DropdownButtonFormField<int>(
                  value: _selectedDuration,
                  decoration: InputDecoration(
                    labelText: 'Estimated Duration',
                    prefixIcon: Icon(Icons.timer_outlined, color: theme.colorScheme.primary),
                  ),
                  items: [15, 30, 45, 60, 90, 120]
                      .map((duration) => DropdownMenuItem(
                    value: duration,
                    child: Text('$duration minutes'),
                  ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => _selectedDuration = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_titleController.text.trim().isEmpty || _selectedDueDate == null) {
                  _showFeedbackSnackBar('Title and Due Date are required.', isError: true);
                  return;
                }

                final authService = context.read<AuthService>();
                final taskService = context.read<TaskService>();
                final dashboardVM = context.read<DashboardViewModel>();
                final user = authService.firebaseUser;

                if (user == null) {
                  _showFeedbackSnackBar('Error: Not logged in.', isError: true);
                  return;
                }

                final task = StudyTask(
                  id: const Uuid().v4(),
                  studentId: user.uid,
                  title: _titleController.text.trim(),
                  description: _descriptionController.text.trim(),
                  dueDate: _selectedDueDate!,
                  durationMinutes: _selectedDuration,
                );

                try {
                  await taskService.addTask(task);
                  if (!mounted) return;
                  Navigator.pop(dialogContext);
                  _showFeedbackSnackBar('Task added successfully!', isError: false);

                  // --- FORCE REFRESH ---
                  await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);

                } catch (e) {
                  _showFeedbackSnackBar('Error adding task: ${e.toString()}', isError: true);
                }
              },
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _completeTask(StudyTask task) async {
    final taskService = context.read<TaskService>();
    final authService = context.read<AuthService>();
    final dashboardVM = context.read<DashboardViewModel>();
    final user = authService.firebaseUser;

    try {
      await taskService.completeTask(task);
      if (mounted) {
        _showFeedbackSnackBar('Task completed!', isError: false);
        // --- FORCE REFRESH ---
        if (user != null) {
          await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);
        }
      }
    } catch (e) {
      if (mounted) _showFeedbackSnackBar('Error completing task: ${e.toString()}', isError: true);
    }
  }

  Future<void> _deleteTask(StudyTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: Text('Delete', style: TextStyle(color: Theme.of(context).colorScheme.onError)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final taskService = context.read<TaskService>();
      final authService = context.read<AuthService>();
      final dashboardVM = context.read<DashboardViewModel>();
      final user = authService.firebaseUser;

      try {
        await taskService.deleteTask(task.id);
        if (mounted) {
          _showFeedbackSnackBar('Task deleted.', isError: false);
          // --- FORCE REFRESH ---
          if (user != null) {
            await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);
          }
        }
      } catch (e) {
        if (mounted) _showFeedbackSnackBar('Error deleting task: ${e.toString()}', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<DashboardViewModel>(
      builder: (context, dashboardVM, _) {
        final tasks = dashboardVM.studyTasks;
        // Only show full loading if the list is empty (initial load)
        final isLoading = dashboardVM.isLoading && tasks.isEmpty;

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text('Study Planner'),
            centerTitle: true,
          ),
          body: isLoading
              ? const LoadingIndicator()
              : tasks.isEmpty
              ? _buildEmptyState(theme)
              : RefreshIndicator(
            onRefresh: () async {
              final user = context.read<AuthService>().firebaseUser;
              if (user != null) {
                await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);
              }
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return _buildTaskCard(task, theme);
              },
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _showAddTaskDialog,
            tooltip: 'Add New Task',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt_outlined,
              size: 80,
              color: theme.colorScheme.primary.withOpacity(0.4),
            ),
            const SizedBox(height: AppConstants.largeSpacing),
            Text(
              'No tasks yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            Text(
              'Tap the + button to add your first study task or assignment.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(StudyTask task, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final bool isCompleted = task.isCompleted;
    final bool isOverdue = !isCompleted && task.dueDate.isBefore(DateTime.now().subtract(const Duration(days: 1)));
    final bool isDueToday = !isCompleted && task.dueDate.year == DateTime.now().year && task.dueDate.month == DateTime.now().month && task.dueDate.day == DateTime.now().day;
    final int daysUntilDue = task.dueDate.difference(DateTime.now()).inDays;

    Color statusColor = isOverdue ? colorScheme.error : (isDueToday ? AppColors.warning : colorScheme.primary);
    String statusText;
    if (isCompleted) {
      statusColor = AppColors.success;
      statusText = 'Completed';
    } else if (isOverdue) {
      statusText = 'Overdue';
    } else if (isDueToday) {
      statusText = 'Due Today';
    } else if (daysUntilDue == 1) {
      statusText = 'Due Tomorrow';
    } else {
      statusText = 'Due in ${daysUntilDue + 1} days';
    }

    return Card(
      margin: const EdgeInsets.symmetric(
          vertical: AppConstants.smallSpacing / 2,
          horizontal: AppConstants.screenPadding / 2
      ),
      elevation: isCompleted ? 1 : theme.cardTheme.elevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        side: BorderSide(
          color: isCompleted ? Colors.transparent : statusColor.withOpacity(0.5),
          width: 1,
        ),
      ),
      color: isCompleted ? theme.cardColor.withOpacity(0.6) : theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.itemSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCompleted ? Icons.check_circle_outline : Icons.assignment_outlined,
                  color: statusColor,
                  size: 20,
                ),
                const SizedBox(width: AppConstants.smallSpacing),
                Expanded(
                  child: Text(
                    task.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                      color: isCompleted ? colorScheme.onSurfaceVariant : colorScheme.onSurface,
                    ),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                ),
                Chip(
                  label: Text(statusText),
                  labelStyle: textTheme.labelSmall?.copyWith(color: Colors.white),
                  backgroundColor: statusColor,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: AppConstants.smallSpacing),
              Text(
                task.description,
                style: textTheme.bodyMedium?.copyWith(
                  color: isCompleted ? colorScheme.onSurfaceVariant.withOpacity(0.7) : colorScheme.onSurfaceVariant,
                  decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                ),
                maxLines: 2, overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: AppConstants.itemSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 14, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      _listDateFormat.format(task.dueDate),
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(width: AppConstants.mediumSpacing),
                    Icon(Icons.timer_outlined, size: 14, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      '${task.durationMinutes} min',
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
                Row(
                  children: [
                    if (!isCompleted)
                      IconButton(
                        icon: Icon(Icons.check_circle_outline, color: AppColors.success),
                        tooltip: 'Mark as Complete',
                        onPressed: () => _completeTask(task),
                        visualDensity: VisualDensity.compact,
                      ),
                    IconButton(
                      icon: Icon(Icons.delete_outline, color: colorScheme.error),
                      tooltip: 'Delete Task',
                      onPressed: () => _deleteTask(task),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



// lib/services/task_service.dart

import 'package:scholar_path/models/study_task_model.dart';
import 'package:scholar_path/repositories/task_repository.dart';

class TaskService {
  final TaskRepository _taskRepository;

  // Constructor for Dependency Injection
  TaskService(this._taskRepository);

  Future<void> addTask(StudyTask task) async {
    await _taskRepository.addTask(task);
  }

  Future<List<StudyTask>> getUpcomingTasks(String studentId) async {
    // Business logic: only fetch tasks that are not completed
    return await _taskRepository.getTasksByStudent(studentId,
        includeCompleted: false);
  }

  Future<void> completeTask(StudyTask task) async {
    final completedTask = task.copyWith(isCompleted: true);
    await _taskRepository.updateTask(completedTask);
  }

  Future<void> updateTask(StudyTask task) async {
    await _taskRepository.updateTask(task);
  }

  Future<void> deleteTask(String id) async {
    await _taskRepository.deleteTask(id);
  }
}
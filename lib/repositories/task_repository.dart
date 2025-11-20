// lib/repositories/task_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/models/study_task_model.dart';
import 'package:uuid/uuid.dart';

class TaskRepository {
  final CollectionReference _tasks =
  FirebaseFirestore.instance.collection('tasks');
  final Box<StudyTask> _taskBox = Hive.box<StudyTask>('study_tasks');

  // C - Create
  Future<void> addTask(StudyTask task) async {
    try {
      final docId = task.id.isEmpty ? const Uuid().v4() : task.id;
      final taskToSave = task.copyWith(id: docId);

      await _tasks.doc(docId).set(taskToSave.toMap());
      await _taskBox.put(docId, taskToSave);
    } on FirebaseException catch (e) {
      print("❌ TaskRepository - addTask Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // U - Update
  Future<void> updateTask(StudyTask task) async {
    try {
      await _tasks.doc(task.id).update(task.toMap());
      await _taskBox.put(task.id, task);
    } on FirebaseException catch (e) {
      print("❌ TaskRepository - updateTask Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // D - Delete
  Future<void> deleteTask(String id) async {
    try {
      await _tasks.doc(id).delete();
      await _taskBox.delete(id);
    } on FirebaseException catch (e) {
      print("❌ TaskRepository - deleteTask Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // R - Read by Student (Network Only)
  Future<List<StudyTask>> getTasksByStudent(String studentId,
      {bool includeCompleted = false}) async {
    try {
      Query query = _tasks
          .where('studentId', isEqualTo: studentId)
          .orderBy('dueDate', descending: false);

      if (!includeCompleted) {
        query = query.where('isCompleted', isEqualTo: false);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) =>
          StudyTask.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ TaskRepository - getTasksByStudent Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }
}
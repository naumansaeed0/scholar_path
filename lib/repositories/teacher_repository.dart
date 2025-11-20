// lib/repositories/teacher_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/models/teacher_model.dart';

class TeacherRepository {
  final CollectionReference _teachers =
  FirebaseFirestore.instance.collection('teachers');
  final Box<Teacher> _teacherBox = Hive.box<Teacher>('teachers');

  Teacher? getTeacherById(String id) {
    final cachedTeacher = _teacherBox.get(id);
    _fetchAndUpdateCache(id);
    return cachedTeacher;
  }

  /// Wraps synchronous getTeacherById in a Future
  Future<Teacher?> getTeacherByIdFuture(String id) async {
    return getTeacherById(id);
  }

  /// --- ADD THIS NEW METHOD ---
  /// Fetches teacher from network, bypassing cache.
  Future<Teacher?> getTeacherByIdFromNetwork(String id) async {
    try {
      final doc = await _teachers.doc(id).get();
      if (doc.exists) {
        final teacher = Teacher.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _teacherBox.put(id, teacher); // Update cache
        return teacher;
      }
      return null;
    } on FirebaseException catch (e) {
      print("❌ TeacherRepository - getTeacherByIdFromNetwork Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return null;
    }
  }

  /// Private helper to fetch from Firebase and update the cache.
  Future<void> _fetchAndUpdateCache(String id) async {
    try {
      final doc = await _teachers.doc(id).get();
      if (doc.exists) {
        final teacher =
        Teacher.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _teacherBox.put(id, teacher);
      }
    } on FirebaseException catch (e) {
      print("❌ TeacherRepository - _fetchAndUpdateCache Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Add new teacher
  Future<void> addTeacher(Teacher teacher) async {
    try {
      await _teachers.doc(teacher.id).set(teacher.toMap());
      await _teacherBox.put(teacher.id, teacher);
    } on FirebaseException catch (e) {
      print("❌ TeacherRepository - addTeacher Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Update teacher data
  Future<void> updateTeacher(Teacher teacher) async {
    try {
      await _teachers.doc(teacher.id).update(teacher.toMap());
      await _teacherBox.put(teacher.id, teacher);
    } on FirebaseException catch (e) {
      print("❌ TeacherRepository - updateTeacher Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// "Deletes" a teacher by archiving it.
  Future<void> deleteTeacher(String id) async {
    try {
      await _teachers.doc(id).update({'archived': true});

      final cachedTeacher = _teacherBox.get(id);
      if (cachedTeacher != null) {
        await _teacherBox.put(id, cachedTeacher.copyWith(archived: true));
      }
    } on FirebaseException catch (e) {
      print("❌ TeacherRepository - deleteTeacher Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // --- QUERY METHODS (Network Only) ---

  Future<List<Teacher>> getAllTeachers() async {
    try {
      final snap = await _teachers.where('archived', isEqualTo: false).get();
      return snap.docs
          .map((doc) =>
          Teacher.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ TeacherRepository - getAllTeachers Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }
}
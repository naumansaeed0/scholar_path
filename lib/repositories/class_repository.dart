// lib/repositories/class_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/models/class_model.dart';

class ClassRepository {
  final CollectionReference _classes =
  FirebaseFirestore.instance.collection('classes');
  final Box<ClassModel> _classBox = Hive.box<ClassModel>('classes');

  /// Get class by ID using a "stale-while-revalidate" strategy.
  ClassModel? getClassById(String id) {
    // 1. "Stale": Return cached data immediately.
    final cachedClass = _classBox.get(id);

    // 2. "Revalidate": Start a background fetch to update the cache.
    _fetchAndUpdateCache(id);

    return cachedClass;
  }

  /// Private helper to fetch from Firebase and update the cache.
  Future<void> _fetchAndUpdateCache(String id) async {
    try {
      final doc = await _classes.doc(id).get();
      if (doc.exists) {
        final classModel =
        ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _classBox.put(id, classModel);
      }
    } on FirebaseException catch (e) {
      print("❌ ClassRepository - _fetchAndUpdateCache Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Add new class
  Future<void> addClass(ClassModel classModel) async {
    try {
      await _classes.doc(classModel.id).set(classModel.toMap());
      await _classBox.put(classModel.id, classModel);
    } on FirebaseException catch (e) {
      print("❌ ClassRepository - addClass Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Update class data
  Future<void> updateClass(ClassModel classModel) async {
    try {
      await _classes.doc(classModel.id).update(classModel.toMap());
      await _classBox.put(classModel.id, classModel);
    } on FirebaseException catch (e) {
      print("❌ ClassRepository - updateClass Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// "Deletes" a class by archiving it.
  Future<void> deleteClass(String id) async {
    try {
      // Update in Firebase
      await _classes.doc(id).update({'archived': true});

      // Update in cache
      final cachedClass = _classBox.get(id);
      if (cachedClass != null) {
        await _classBox.put(id, cachedClass.copyWith(archived: true));
      }
    } on FirebaseException catch (e) {
      print("❌ ClassRepository - deleteClass Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // --- QUERY METHODS (Network Only) ---

  Future<List<ClassModel>> getAllClasses() async {
    try {
      final snap = await _classes.where('archived', isEqualTo: false).get();
      return snap.docs
          .map((doc) =>
          ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ ClassRepository - getAllClasses Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<ClassModel>> getClassesByTeacher(String teacherId) async {
    try {
      final snap = await _classes
          .where('teacherId', isEqualTo: teacherId)
          .where('archived', isEqualTo: false)
          .get();
      return snap.docs
          .map((doc) =>
          ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ ClassRepository - getClassesByTeacher Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<ClassModel>> getClassesByStudent(String studentId) async {
    try {
      final snap = await _classes
          .where('studentIds', arrayContains: studentId)
          .where('archived', isEqualTo: false)
          .get();
      return snap.docs
          .map((doc) =>
          ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ ClassRepository - getClassesByStudent Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }
}
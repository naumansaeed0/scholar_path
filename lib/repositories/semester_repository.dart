// lib/repositories/semester_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/models/semester_model.dart';

class SemesterRepository {
  final CollectionReference _semesters =
  FirebaseFirestore.instance.collection('semesters');
  final Box<Semester> _semesterBox = Hive.box<Semester>('semesters');

  /// Get semester by ID using a "stale-while-revalidate" strategy.
  Semester? getSemesterById(String id) {
    // 1. "Stale": Return cached data immediately.
    final cachedSemester = _semesterBox.get(id);

    // 2. "Revalidate": Start a background fetch to update the cache.
    _fetchAndUpdateCache(id);

    return cachedSemester;
  }

  /// Private helper to fetch from Firebase and update the cache.
  Future<void> _fetchAndUpdateCache(String id) async {
    try {
      final doc = await _semesters.doc(id).get();
      if (doc.exists) {
        final semester =
        Semester.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _semesterBox.put(id, semester);
      }
    } on FirebaseException catch (e) {
      print("❌ SemesterRepository - _fetchAndUpdateCache Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Add new semester
  Future<void> addSemester(Semester semester) async {
    try {
      await _semesters.doc(semester.id).set(semester.toMap());
      await _semesterBox.put(semester.id, semester);
    } on FirebaseException catch (e) {
      print("❌ SemesterRepository - addSemester Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Update semester data
  Future<void> updateSemester(Semester semester) async {
    try {
      await _semesters.doc(semester.id).update(semester.toMap());
      await _semesterBox.put(semester.id, semester);
    } on FirebaseException catch (e) {
      print("❌ SemesterRepository - updateSemester Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// "Deletes" a semester by archiving it.
  Future<void> deleteSemester(String id) async {
    try {
      await _semesters.doc(id).update({'archived': true});

      final cachedSemester = _semesterBox.get(id);
      if (cachedSemester != null) {
        await _semesterBox.put(id, cachedSemester.copyWith(archived: true));
      }
    } on FirebaseException catch (e) {
      print("❌ SemesterRepository - deleteSemester Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // --- QUERY METHODS (Network Only) ---

  Future<List<Semester>> getAllSemesters() async {
    try {
      final snap = await _semesters.where('archived', isEqualTo: false).get();
      return snap.docs
          .map((doc) =>
          Semester.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ SemesterRepository - getAllSemesters Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }
}
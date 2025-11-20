// lib/repositories/quiz_result_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/models/quiz_result.dart';

class QuizResultRepository {
  final CollectionReference _results =
  FirebaseFirestore.instance.collection('quiz_results');
  final Box<QuizResult> _quizResultBox = Hive.box<QuizResult>('quiz_results');

  /// Get quiz result by ID using a "stale-while-revalidate" strategy.
  QuizResult? getResultById(String id) {
    // 1. "Stale": Return cached data immediately.
    final cachedResult = _quizResultBox.get(id);

    // 2. "Revalidate": Start a background fetch to update the cache.
    _fetchAndUpdateCache(id);

    return cachedResult;
  }

  /// Private helper to fetch from Firebase and update the cache.
  Future<void> _fetchAndUpdateCache(String id) async {
    try {
      final doc = await _results.doc(id).get();
      if (doc.exists) {
        final result =
        QuizResult.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _quizResultBox.put(id, result);
      }
    } on FirebaseException catch (e) {
      print("❌ QuizResultRepository - _fetchAndUpdateCache Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Add new quiz result
  Future<void> addResult(QuizResult result) async {
    try {
      await _results.doc(result.id).set(result.toMap());
      await _quizResultBox.put(result.id, result);
    } on FirebaseException catch (e) {
      print("❌ QuizResultRepository - addResult Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Update quiz result data
  Future<void> updateResult(QuizResult result) async {
    try {
      await _results.doc(result.id).update(result.toMap());
      await _quizResultBox.put(result.id, result);
    } on FirebaseException catch (e) {
      print("❌ QuizResultRepository - updateResult Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Delete quiz result by ID
  Future<void> deleteResult(String id) async {
    try {
      await _results.doc(id).delete();
      await _quizResultBox.delete(id);
    } on FirebaseException catch (e) {
      print("❌ QuizResultRepository - deleteResult Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // --- QUERY METHODS (Network Only) ---

  Future<List<QuizResult>> getAllResults() async {
    try {
      final snapshot = await _results.get();
      return snapshot.docs
          .map((doc) =>
          QuizResult.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ QuizResultRepository - getAllResults Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<QuizResult>> getResultsByStudent(String studentId) async {
    try {
      final snapshot =
      await _results.where('studentId', isEqualTo: studentId).get();
      return snapshot.docs
          .map((doc) =>
          QuizResult.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ QuizResultRepository - getResultsByStudent Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<QuizResult>> getResultsByQuiz(String quizId) async {
    try {
      final snapshot = await _results.where('quizId', isEqualTo: quizId).get();
      return snapshot.docs
          .map((doc) =>
          QuizResult.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ QuizResultRepository - getResultsByQuiz Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }
}
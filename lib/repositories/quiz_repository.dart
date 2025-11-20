// lib/repositories/quiz_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/models/quiz_model.dart';

class QuizRepository {
  final CollectionReference _quizzes =
  FirebaseFirestore.instance.collection('quizzes');
  final Box<QuizModel> _quizBox = Hive.box<QuizModel>('quizzes');

  /// Get quiz by ID using a "stale-while-revalidate" strategy.
  QuizModel? getQuizById(String id) {
    // 1. "Stale": Return cached data immediately.
    final cachedQuiz = _quizBox.get(id);

    // 2. "Revalidate": Start a background fetch to update the cache.
    _fetchAndUpdateCache(id);

    return cachedQuiz;
  }

  /// Private helper to fetch from Firebase and update the cache.
  Future<void> _fetchAndUpdateCache(String id) async {
    try {
      final doc = await _quizzes.doc(id).get();
      if (doc.exists) {
        final quiz =
        QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _quizBox.put(id, quiz);
      }
    } on FirebaseException catch (e) {
      print("❌ QuizRepository - _fetchAndUpdateCache Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Add new quiz
  Future<void> addQuiz(QuizModel quiz) async {
    try {
      await _quizzes.doc(quiz.id).set(quiz.toMap());
      await _quizBox.put(quiz.id, quiz);
    } on FirebaseException catch (e) {
      print("❌ QuizRepository - addQuiz Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Update quiz data
  Future<void> updateQuiz(QuizModel quiz) async {
    try {
      await _quizzes.doc(quiz.id).update(quiz.toMap());
      await _quizBox.put(quiz.id, quiz);
    } on FirebaseException catch (e) {
      print("❌ QuizRepository - updateQuiz Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// "Deletes" a quiz by archiving it.
  Future<void> deleteQuiz(String id) async {
    try {
      await _quizzes.doc(id).update({'archived': true});

      final cachedQuiz = _quizBox.get(id);
      if (cachedQuiz != null) {
        await _quizBox.put(id, cachedQuiz.copyWith(archived: true));
      }
    } on FirebaseException catch (e) {
      print("❌ QuizRepository - deleteQuiz Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Submit quiz results (writes to a different collection)
  Future<void> submitQuiz({
    required String studentId,
    required String quizId,
    required List<int> answers,
    required int score,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('quiz_submissions').add({
        'studentId': studentId,
        'quizId': quizId,
        'answers': answers,
        'score': score,
        'totalQuestions': answers.length,
        'submittedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      print("❌ QuizRepository - submitQuiz Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // --- QUERY METHODS (Network Only) ---

  Future<List<QuizModel>> getAllQuizzes() async {
    try {
      final snap = await _quizzes.where('archived', isEqualTo: false).get();
      return snap.docs
          .map((d) => QuizModel.fromMap(d.data() as Map<String, dynamic>, d.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ QuizRepository - getAllQuizzes Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  // Note: Your getQuizzesForStudent and getQuizzesByStudent are complex and
  //       rely on multiple queries. They are left as network-only for now.
  //       Added try-catch for safety.

  Future<List<QuizModel>> getQuizzesForStudent(
      String studentId, List<String> classIds) async {
    try {
      // Firestore 'whereIn' queries are limited to 10 items
      final classIdChunks = (classIds.length > 10) ? classIds.take(10) : classIds;
      if (classIdChunks.isEmpty) return []; // Avoid empty 'whereIn' query

      final classQuery = await _quizzes
          .where('scope', isEqualTo: 'class')
          .where('classId', whereIn: classIdChunks.toList())
          .where('archived', isEqualTo: false)
          .get();

      final personalQuery = await _quizzes
          .where('scope', isEqualTo: 'personal')
          .where('targetStudentIds', arrayContains: studentId)
          .where('archived', isEqualTo: false)
          .get();

      return [
        ...classQuery.docs.map(
                (d) => QuizModel.fromMap(d.data() as Map<String, dynamic>, d.id)),
        ...personalQuery.docs.map(
                (d) => QuizModel.fromMap(d.data() as Map<String, dynamic>, d.id)),
      ];
    } on FirebaseException catch (e) {
      print("❌ QuizRepository - getQuizzesForStudent Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<QuizModel>> getQuizzesByClass(String classId) async {
    try {
      final querySnapshot = await _quizzes
          .where('scope', isEqualTo: 'class')
          .where('classId', isEqualTo: classId)
          .where('archived', isEqualTo: false)
          .get();

      return querySnapshot.docs
          .map((doc) => QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ QuizRepository - getQuizzesByClass Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<QuizModel>> getQuizzesByStudent(String studentId) async {
    try {
      final classQuery = await FirebaseFirestore.instance
          .collection('classes')
          .where('studentIds', arrayContains: studentId)
          .where('archived', isEqualTo: false)
          .get();

      final classIds = classQuery.docs.map((doc) => doc.id).toList();

      if (classIds.isEmpty) return [];

      // Handle Firestore 'whereIn' limit
      final classIdChunks = (classIds.length > 10) ? classIds.take(10) : classIds;

      final quizQuery = await _quizzes
          .where('classId', whereIn: classIdChunks.toList())
          .where('archived', isEqualTo: false)
          .get();

      return quizQuery.docs
          .map((doc) => QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ QuizRepository - getQuizzesByStudent Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }
}
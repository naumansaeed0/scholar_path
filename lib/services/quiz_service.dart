// lib/services/quiz_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/repositories/quiz_repository.dart';

class QuizService {
  final QuizRepository _quizRepository;
  final CollectionReference _quizzesCollection =
  FirebaseFirestore.instance.collection('quizzes');

  // Constructor for Dependency Injection
  QuizService(this._quizRepository);

  Future<void> addQuiz(QuizModel quiz) async {
    await _quizRepository.addQuiz(quiz);
  }

  /// Get quiz by ID (uses fast, synchronous cache)
  QuizModel? getQuiz(String id) {
    return _quizRepository.getQuizById(id);
  }

  // --- NEW HELPER METHOD ---
  /// Wraps the synchronous getQuiz method in a Future for use with Future.wait.
  Future<QuizModel?> getQuizByIdFuture(String id) async {
    // Simply calls the synchronous method.
    return getQuiz(id);
    // Note: The background cache update is handled by the repository's getQuizById.
  }
  // -------------------------


  Future<List<QuizModel>> getAllQuizzes() async {
    return await _quizRepository.getAllQuizzes();
  }

  Future<void> updateQuiz(QuizModel quiz) async {
    await _quizRepository.updateQuiz(quiz);
  }

  Future<void> deleteQuiz(String id) async {
    await _quizRepository.deleteQuiz(id);
  }

  Future<List<QuizModel>> getQuizzesByClass(String classId) async {
    return await _quizRepository.getQuizzesByClass(classId);
  }

  Future<List<QuizModel>> getQuizzesByStudent(String studentId) async {
    return await _quizRepository.getQuizzesByStudent(studentId);
  }

  Future<void> submitQuiz({
    required String studentId,
    required String quizId,
    required List<int> answers,
    required int score,
  }) async {
    await _quizRepository.submitQuiz(
      studentId: studentId,
      quizId: quizId,
      answers: answers,
      score: score,
    );
  }

  // --- REFACTORED STREAM METHODS ---
  Stream<QuizModel?> getQuizStream(String id) { /* ... as before ... */
    return _quizzesCollection.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    });
  }
  Stream<List<QuizModel>> getAllQuizzesStream() { /* ... as before ... */
    return _quizzesCollection
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
  Stream<List<QuizModel>> getQuizzesByClassStream(String classId) { /* ... as before ... */
    return _quizzesCollection
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
  Stream<List<QuizModel>> getQuizzesByStudentStream(String studentId) { /* ... as before ... */
    // Note: This logic might need adjustment based on how student quizzes are structured
    // Assuming 'studentIds' is a field for direct assignment, or needs class lookup like repo
    return _quizzesCollection
    // This query might be incorrect depending on your data structure
    // If quizzes are only linked via class, use the getQuizzesByStudent logic
        .where('ownerStudentId', isEqualTo: studentId) // Assuming personal quizzes
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
  Stream<List<QuizModel>> getQuizzesByTeacherStream(String teacherId) { /* ... as before ... */
    return _quizzesCollection
        .where('createdByUserId', isEqualTo: teacherId)
        .where('archived', isEqualTo: false) // Added missing filter
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
}
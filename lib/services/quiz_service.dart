// lib/services/quiz_service.dart (FINAL CODE)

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

  // FIX: This method needs to be implemented to correctly fetch student-created quizzes.
  // Assuming the QuizRepository handles the database query logic correctly, we call the repository.
  Future<List<QuizModel>> getQuizzesByStudent(String studentId) async {
    // Note: This method should fetch quizzes where createdByUserId == studentId
    // or ownerStudentId == studentId. The repository should contain the query logic.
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
  // The stream methods below use direct Firestore access which bypasses the repository.
  // Since the repository methods above are awaited by the ViewModel, the app relies
  // on the repository for non-stream fetches. The stream logic below is fine,
  // but for consistency, should match the fields used by the repository's queries.

  Stream<QuizModel?> getQuizStream(String id) {
    return _quizzesCollection.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    });
  }
  Stream<List<QuizModel>> getAllQuizzesStream() {
    return _quizzesCollection
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
  Stream<List<QuizModel>> getQuizzesByClassStream(String classId) {
    return _quizzesCollection
        .where('classId', isEqualTo: classId)
        .where('archived', isEqualTo: false) // Added consistency filter
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  // The stream logic to fetch student quizzes is CORRECTLY looking at 'createdByUserId'
  // which matches the AI generated quiz data you provided.
  Stream<List<QuizModel>> getQuizzesByStudentStream(String studentId) {
    return _quizzesCollection
        .where('createdByUserId', isEqualTo: studentId)
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Stream<List<QuizModel>> getQuizzesByTeacherStream(String teacherId) {
    return _quizzesCollection
        .where('createdByUserId', isEqualTo: teacherId)
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_model.dart';
import '../repositories/quiz_repository.dart';

class QuizService {
  final QuizRepository _quizRepository = QuizRepository();
  final CollectionReference _quizzesCollection = FirebaseFirestore.instance.collection('quizzes');

  Future<void> addQuiz(QuizModel quiz) async {
    await _quizRepository.addQuiz(quiz);
  }

  Future<QuizModel?> getQuiz(String id) async {
    return await _quizRepository.getQuizById(id);
  }

  Future<List<QuizModel>> getAllQuizzes() async {
    return await _quizRepository.getAllQuizzes();
  }

  Future<void> updateQuiz(QuizModel quiz) async {
    await _quizRepository.updateQuiz(quiz);
  }

  Future<void> deleteQuiz(String id) async {
    await _quizRepository.deleteQuiz(id);
  }

  // 🔹 Extra (matches repo/plan)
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

  // Stream methods for real-time updates

  /// Stream a single quiz by ID
  Stream<DocumentSnapshot> getQuizStream(String id) {
    return _quizzesCollection.doc(id).snapshots();
  }

  /// Stream all quizzes
  Stream<QuerySnapshot> getAllQuizzesStream() {
    return _quizzesCollection.where('archived', isEqualTo: false).snapshots();
  }

  /// Stream quizzes by class
  Stream<QuerySnapshot> getQuizzesByClassStream(String classId) {
    return _quizzesCollection.where('classId', isEqualTo: classId).snapshots();
  }

  /// Stream quizzes by student
  Stream<QuerySnapshot> getQuizzesByStudentStream(String studentId) {
    return _quizzesCollection.where('studentIds', arrayContains: studentId).snapshots();
  }

  /// Stream quizzes by teacher
  Stream<QuerySnapshot> getQuizzesByTeacherStream(String teacherId) {
    return _quizzesCollection.where('createdByUserId', isEqualTo: teacherId).snapshots();
  }
}

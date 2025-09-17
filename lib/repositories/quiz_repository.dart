import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_model.dart';

class QuizRepository {
  final _db = FirebaseFirestore.instance;

  /// 🔹 Get all quizzes (optionally filter by userId)
  Stream<List<Quiz>> getAllQuizzes({String? userId}) {
    Query<Map<String, dynamic>> query =
    _db.collection("quizzes").orderBy("generatedAt", descending: true);

    if (userId != null) {
      query = query.where("userId", isEqualTo: userId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Quiz.fromFirestore(doc.id, doc.data()))
          .toList();
    });
  }

  /// 🔹 Get a quiz by fileId
  Future<Quiz?> getQuizByFileId(String fileId) async {
    final doc = await _db.collection("quizzes").doc(fileId).get();
    if (!doc.exists) return null;
    return Quiz.fromFirestore(doc.id, doc.data()!);
  }

  /// 🔹 Save or update quiz
  Future<void> saveQuiz(Quiz quiz) async {
    await _db.collection("quizzes").doc(quiz.fileId).set(quiz.toJson());
  }

  /// 🔹 Delete a quiz
  Future<void> deleteQuiz(String fileId) async {
    await _db.collection("quizzes").doc(fileId).delete();
  }
}

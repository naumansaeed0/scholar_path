import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/quiz_model.dart';

class QuizRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'quizzes';

  // Add a new quiz
  Future<void> addQuiz(Quiz quiz) async {
    await _db.collection(_collection).doc(quiz.id).set(quiz.toMap());
  }

  // Get a quiz by ID
  Future<Quiz?> getQuizById(String id) async {
    final doc = await _db.collection(_collection).doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return Quiz.fromMap(data, doc.id);
  }

  // Stream all quizzes
  Stream<List<Quiz>> getAllQuizzes() {
    return _db.collection(_collection).snapshots().map(
          (snap) => snap.docs
          .map((d) => Quiz.fromMap(d.data(), d.id))
          .toList(),
    );
  }

  // Stream quizzes filtered by classId
  Stream<List<Quiz>> getQuizzesByClass(String classId) {
    return _db
        .collection(_collection)
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map(
          (snap) => snap.docs
          .map((d) => Quiz.fromMap(d.data(), d.id))
          .toList(),
    );
  }

  // Update a quiz by ID
  Future<void> updateQuiz(String id, Map<String, dynamic> updates) async {
    await _db.collection(_collection).doc(id).update(updates);
  }

  // Delete a quiz by ID
  Future<void> deleteQuiz(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }
}

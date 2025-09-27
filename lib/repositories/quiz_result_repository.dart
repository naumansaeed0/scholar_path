// repositories/quiz_result_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_result.dart';

class QuizResultRepository {
  final CollectionReference _results =
  FirebaseFirestore.instance.collection('quiz_results');

  Future<void> addResult(QuizResult result) async {
    await _results.doc(result.id).set(result.toMap());
  }

  Future<QuizResult?> getResultById(String id) async {
    final doc = await _results.doc(id).get();
    if (!doc.exists) return null;
    // pass both map and doc.id to match the model's factory signature
    return QuizResult.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<List<QuizResult>> getAllResults() async {
    final snapshot = await _results.get();
    return snapshot.docs
        .map((doc) => QuizResult.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> updateResult(QuizResult result) async {
    await _results.doc(result.id).update(result.toMap());
  }

  Future<void> deleteResult(String id) async {
    await _results.doc(id).delete();
  }

  Future<List<QuizResult>> getResultsByStudent(String studentId) async {
    final snapshot =
    await _results.where('studentId', isEqualTo: studentId).get();
    return snapshot.docs
        .map((doc) => QuizResult.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }
  Future<List<QuizResult>> getResultsByQuiz(String quizId) async {
    final snapshot =
    await _results.where('quizId', isEqualTo: quizId).get();
    return snapshot.docs
        .map((doc) => QuizResult.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

}

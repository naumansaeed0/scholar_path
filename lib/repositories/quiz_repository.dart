import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_model.dart';

class QuizRepository {
  final CollectionReference _quizzes =
  FirebaseFirestore.instance.collection('quizzes');

  Future<void> addQuiz(QuizModel quiz) async {
    await _quizzes.doc(quiz.id).set(quiz.toMap());
  }

  Future<QuizModel?> getQuizById(String id) async {
    final doc = await _quizzes.doc(id).get();
    if (!doc.exists) return null;
    return QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<List<QuizModel>> getAllQuizzes() async {
    final snap = await _quizzes.where('archived', isEqualTo: false).get();
    return snap.docs.map((d) => QuizModel.fromMap(d.data() as Map<String, dynamic>, d.id)).toList();
  }

  Future<List<QuizModel>> getQuizzesForStudent(String studentId, List<String> classIds) async {
    final classQuery = await _quizzes
        .where('scope', isEqualTo: 'class')
        .where('classId', whereIn: classIds.take(10).toList())
        .where('archived', isEqualTo: false)
        .get();

    final personalQuery = await _quizzes
        .where('scope', isEqualTo: 'personal')
        .where('targetStudentIds', arrayContains: studentId)
        .where('archived', isEqualTo: false)
        .get();

    return [
      ...classQuery.docs.map((d) => QuizModel.fromMap(d.data() as Map<String, dynamic>, d.id)),
      ...personalQuery.docs.map((d) => QuizModel.fromMap(d.data() as Map<String, dynamic>, d.id)),
    ];
  }

  Future<void> updateQuiz(QuizModel quiz) async {
    await _quizzes.doc(quiz.id).update(quiz.toMap());
  }

  Future<void> deleteQuiz(String id) async {
    await _quizzes.doc(id).update({'archived': true});
  }
  Future<List<QuizModel>> getQuizzesByClass(String classId) async {
    final querySnapshot = await _quizzes
        .where('scope', isEqualTo: 'class')
        .where('classId', isEqualTo: classId)
        .where('archived', isEqualTo: false)
        .get();

    return querySnapshot.docs
        .map((doc) => QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<QuizModel>> getQuizzesByStudent(String studentId) async {
    final classQuery = await FirebaseFirestore.instance
        .collection('classes')
        .where('studentIds', arrayContains: studentId)
        .where('archived', isEqualTo: false)
        .get();

    final classIds = classQuery.docs.map((doc) => doc.id).toList();

    if (classIds.isEmpty) return [];

    final quizQuery = await _quizzes
        .where('classId', whereIn: classIds.take(10).toList())
        .where('archived', isEqualTo: false)
        .get();

    return quizQuery.docs
        .map((doc) => QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> submitQuiz({
    required String studentId,
    required String quizId,
    required List<int> answers,
    required int score,
  }) async {
    await FirebaseFirestore.instance
        .collection('quiz_submissions')
        .add({
      'studentId': studentId,
      'quizId': quizId,
      'answers': answers,
      'score': score,
      'totalQuestions': answers.length,
      'submittedAt': FieldValue.serverTimestamp(),
    });
  }

}

import 'package:cloud_firestore/cloud_firestore.dart';

class QuizService {
  final _firestore = FirebaseFirestore.instance;

  /// 🔹 Create a new quiz (initially not approved)
  Future<void> createQuiz(Map<String, dynamic> quizData) async {
    await _firestore.collection('quizzes').add({
      ...quizData,
      'approved': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// 🔹 Approve quiz (teacher reviewed & ready for students)
  Future<void> approveQuiz(String quizId) async {
    await _firestore.collection('quizzes').doc(quizId).update({
      'approved': true,
    });
  }

  /// 🔹 Assign quiz to a class
  Future<void> assignQuizToClass(String quizId, String classId) async {
    await _firestore.collection('quizzes').doc(quizId).update({
      'assignedClassId': classId,
    });
  }

  /// 🔹 Fetch all quizzes of a teacher
  Stream<QuerySnapshot> getTeacherQuizzes(String teacherId) {
    return _firestore
        .collection('quizzes')
        .where('teacherId', isEqualTo: teacherId)
        .snapshots();
  }

  /// 🔹 Fetch approved quizzes for a student’s class
  Stream<QuerySnapshot> getStudentQuizzes(String classId) {
    return _firestore
        .collection('quizzes')
        .where('approved', isEqualTo: true)
        .where('assignedClassId', isEqualTo: classId)
        .snapshots();
  }

  /// 🔹 Record student quiz attempt & result
  Future<void> recordQuizResult({
    required String quizId,
    required String studentId,
    required int score,
    required int total,
  }) async {
    await _firestore.collection('quiz_results').add({
      'quizId': quizId,
      'studentId': studentId,
      'score': score,
      'total': total,
      'attemptedAt': FieldValue.serverTimestamp(),
    });
  }

  /// 🔹 Get quiz results for a student
  Stream<QuerySnapshot> getStudentResults(String studentId) {
    return _firestore
        .collection('quiz_results')
        .where('studentId', isEqualTo: studentId)
        .snapshots();
  }

  /// 🔹 Get results for a quiz (all students)
  Stream<QuerySnapshot> getQuizResults(String quizId) {
    return _firestore
        .collection('quiz_results')
        .where('quizId', isEqualTo: quizId)
        .snapshots();
  }
}

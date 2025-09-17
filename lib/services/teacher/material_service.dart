import 'package:cloud_firestore/cloud_firestore.dart';

class MaterialService {
  final _firestore = FirebaseFirestore.instance;

  /// 🔹 Upload new study material (initially not approved)
  Future<void> uploadMaterial(Map<String, dynamic> materialData) async {
    await _firestore.collection('materials').add({
      ...materialData,
      'approved': false,
      'inLibrary': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// 🔹 Approve material (teacher checks & allows student access)
  Future<void> approveMaterial(String materialId) async {
    await _firestore.collection('materials').doc(materialId).update({
      'approved': true,
    });
  }

  /// 🔹 Reject material
  Future<void> rejectMaterial(String materialId) async {
    await _firestore.collection('materials').doc(materialId).update({
      'approved': false,
    });
  }

  /// 🔹 Publish material to the Library (visible to all users)
  Future<void> publishToLibrary(String materialId) async {
    await _firestore.collection('materials').doc(materialId).update({
      'inLibrary': true,
    });
  }

  /// 🔹 Fetch all materials of a teacher
  Stream<QuerySnapshot> getTeacherMaterials(String teacherId) {
    return _firestore
        .collection('materials')
        .where('teacherId', isEqualTo: teacherId)
        .snapshots();
  }

  /// 🔹 Fetch library materials (only approved & published)
  Stream<QuerySnapshot> getLibraryMaterials() {
    return _firestore
        .collection('materials')
        .where('approved', isEqualTo: true)
        .where('inLibrary', isEqualTo: true)
        .snapshots();
  }

  /// 🔹 Add AI rating placeholder (to be updated with actual model later)
  Future<void> addAIRating(String materialId, double aiScore) async {
    await _firestore.collection('materials').doc(materialId).update({
      'aiRating': aiScore,
    });
  }

  /// 🔹 Add User rating
  Future<void> addUserRating(String materialId, double rating) async {
    final docRef = _firestore.collection('materials').doc(materialId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      final currentRatings = snapshot['userRatings'] ?? [];
      currentRatings.add(rating);
      transaction.update(docRef, {'userRatings': currentRatings});
    });
  }
}

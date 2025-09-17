import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/material_model.dart';

class MaterialRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addMaterial(MaterialModel material) async {
    await _db.collection('materials').doc(material.id).set(material.toMap());
  }

  Future<MaterialModel?> getMaterialById(String id) async {
    final doc = await _db.collection('materials').doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return MaterialModel.fromMap(data, doc.id);
  }

  Stream<List<MaterialModel>> getAllMaterials() {
    return _db.collection('materials').snapshots().map(
          (snap) => snap.docs
          .map((d) =>
          MaterialModel.fromMap(d.data() as Map<String, dynamic>, d.id))
          .toList(),
    );
  }

  Stream<List<MaterialModel>> getMaterialsByStudent(String studentId) {
    return _db
        .collection('materials')
        .where('uploadedByUserId', isEqualTo: studentId)
        .snapshots()
        .map(
          (snap) => snap.docs
          .map((d) =>
          MaterialModel.fromMap(d.data() as Map<String, dynamic>, d.id))
          .toList(),
    );
  }

  Future<void> updateMaterial(String id, Map<String, dynamic> updates) async {
    await _db.collection('materials').doc(id).update(updates);
  }

  Future<void> deleteMaterial(String id) async {
    await _db.collection('materials').doc(id).delete();
  }

  // 🔹 NEW for LibraryScreen
  Stream<List<MaterialModel>> getPendingMaterialsStream() {
    return _db
        .collection('materials')
        .where('approved', isEqualTo: false)
        .snapshots()
        .map(
          (snap) => snap.docs
          .map((d) =>
          MaterialModel.fromMap(d.data() as Map<String, dynamic>, d.id))
          .toList(),
    );
  }

  Stream<List<MaterialModel>> getPublishedMaterialsStream() {
    return _db
        .collection('materials')
        .where('approved', isEqualTo: true)
        .snapshots()
        .map(
          (snap) => snap.docs
          .map((d) =>
          MaterialModel.fromMap(d.data(), d.id))
          .toList(),
    );
  }

  Future<void> approveMaterial(String id) async {
    await _db.collection('materials').doc(id).update({
      'approved': true,
      'publishedAt': FieldValue.serverTimestamp(),
    });
  }
}

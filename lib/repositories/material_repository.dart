import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/material_model.dart';

class MaterialRepository {
  final CollectionReference _materials =
  FirebaseFirestore.instance.collection('materials');

  Future<void> addMaterial(MaterialModel material) async {
    await _materials.doc(material.id).set(material.toMap());
  }

  Future<MaterialModel?> getMaterialById(String id) async {
    final doc = await _materials.doc(id).get();
    if (!doc.exists) return null;
    return MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<List<MaterialModel>> getAllMaterials() async {
    final querySnapshot = await _materials.get();
    return querySnapshot.docs
        .map((doc) => MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> updateMaterial(MaterialModel material) async {
    await _materials.doc(material.id).update(material.toMap());
  }

  Future<void> deleteMaterial(String id) async {
    await _materials.doc(id).delete();
  }

  // 🔹 New methods for filtering

  Future<List<MaterialModel>> getMaterialsByStudent(String studentId) async {
    final querySnapshot = await _materials
        .where('ownerStudentId', isEqualTo: studentId)
        .get();
    return querySnapshot.docs
        .map((doc) => MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<MaterialModel>> getMaterialsByClass(String classId) async {
    final querySnapshot = await _materials
        .where('classId', isEqualTo: classId)
        .get();
    return querySnapshot.docs
        .map((doc) => MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }
}

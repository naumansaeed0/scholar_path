import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/material_model.dart';
import '../repositories/material_repository.dart';

class MaterialService {
  final MaterialRepository _materialRepository = MaterialRepository();
  final CollectionReference _materialsCollection = FirebaseFirestore.instance.collection('materials');

  Future<void> addMaterial(MaterialModel material) async {
    await _materialRepository.addMaterial(material);
  }

  Future<MaterialModel?> getMaterial(String id) async {
    return await _materialRepository.getMaterialById(id);
  }

  Future<List<MaterialModel>> getAllMaterials() async {
    return await _materialRepository.getAllMaterials();
  }

  Future<void> updateMaterial(MaterialModel material) async {
    await _materialRepository.updateMaterial(material);
  }

  Future<void> deleteMaterial(String id) async {
    await _materialRepository.deleteMaterial(id);
  }

  // 🔹 Approve material (sets isApproved to true)
  Future<void> approveMaterial(String id) async {
    final material = await _materialRepository.getMaterialById(id);
    if (material != null) {
      final updatedMaterial = material.copyWith(isApproved: true);
      await _materialRepository.updateMaterial(updatedMaterial);
    }
  }

  // 🔹 Extra methods matching repo (important for idea/plan)
  Future<List<MaterialModel>> getMaterialsByStudent(String studentId) async {
    return await _materialRepository.getMaterialsByStudent(studentId);
  }

  Future<List<MaterialModel>> getMaterialsByClass(String classId) async {
    return await _materialRepository.getMaterialsByClass(classId);
  }

  // Stream methods for real-time updates

  /// Stream a single material by ID
  Stream<DocumentSnapshot> getMaterialStream(String id) {
    return _materialsCollection.doc(id).snapshots();
  }

  /// Stream all materials
  Stream<QuerySnapshot> getAllMaterialsStream() {
    return _materialsCollection.snapshots();
  }

  /// Stream materials by student (private to student)
  Stream<QuerySnapshot> getMaterialsByStudentStream(String studentId) {
    return _materialsCollection.where('ownerStudentId', isEqualTo: studentId).snapshots();
  }

  /// Stream materials by class
  Stream<QuerySnapshot> getMaterialsByClassStream(String classId) {
    return _materialsCollection.where('classId', isEqualTo: classId).snapshots();
  }
}
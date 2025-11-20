// lib/services/material_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/repositories/material_repository.dart';

class MaterialService {
  final MaterialRepository _materialRepository;
  final CollectionReference _materialsCollection =
  FirebaseFirestore.instance.collection('materials');

  // Constructor for Dependency Injection
  MaterialService(this._materialRepository);

  Future<void> addMaterial(MaterialModel material) async {
    await _materialRepository.addMaterial(material);
  }

  /// Get material by ID (uses fast, synchronous cache)
  MaterialModel? getMaterial(String id) {
    return _materialRepository.getMaterialById(id);
  }

  // --- NEW HELPER METHOD ---
  /// Wraps the synchronous getMaterial method in a Future for use with Future.wait.
  Future<MaterialModel?> getMaterialByIdFuture(String id) async {
    // Simply calls the synchronous method.
    return getMaterial(id);
    // Note: The background cache update is handled by the repository's getMaterialById.
  }
  // -------------------------

  Future<List<MaterialModel>> getAllMaterials() async {
    return await _materialRepository.getAllMaterials();
  }

  Future<void> updateMaterial(MaterialModel material) async {
    await _materialRepository.updateMaterial(material);
  }

  Future<void> deleteMaterial(String id) async {
    await _materialRepository.deleteMaterial(id);
  }

  Future<void> approveMaterial(String id) async {
    final material = _materialRepository.getMaterialById(id);
    if (material != null) {
      final updatedMaterial = material.copyWith(isApproved: true);
      await _materialRepository.updateMaterial(updatedMaterial);
    }
  }

  Future<List<MaterialModel>> getMaterialsByStudent(String studentId) async {
    return await _materialRepository.getMaterialsByStudent(studentId);
  }

  Future<List<MaterialModel>> getMaterialsByClass(String classId) async {
    return await _materialRepository.getMaterialsByClass(classId);
  }

  // --- REFACTORED STREAM METHODS ---
  Stream<MaterialModel?> getMaterialStream(String id) { /* ... as before ... */
    return _materialsCollection.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    });
  }
  Stream<List<MaterialModel>> getAllMaterialsStream() { /* ... as before ... */
    return _materialsCollection.snapshots().map((snapshot) => snapshot.docs
        .map((doc) =>
        MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
  Stream<List<MaterialModel>> getMaterialsByStudentStream(String studentId) { /* ... as before ... */
    return _materialsCollection
        .where('ownerStudentId', isEqualTo: studentId)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
  Stream<List<MaterialModel>> getMaterialsByClassStream(String classId) { /* ... as before ... */
    return _materialsCollection
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
}
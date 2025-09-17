import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/repositories/material_repository.dart';

class MaterialService {
  final MaterialRepository _repo = MaterialRepository();

  Future<void> addMaterial(MaterialModel material) async =>
      _repo.addMaterial(material); // material.fileUrl already has Google Drive URL

  Future<MaterialModel?> getMaterial(String id) async =>
      _repo.getMaterialById(id);

  Stream<List<MaterialModel>> getAllMaterials() => _repo.getAllMaterials();

  Stream<List<MaterialModel>> getMaterialsByStudent(String studentId) =>
      _repo.getMaterialsByStudent(studentId);

  Future<void> updateMaterial(String id, Map<String, dynamic> data) async =>
      _repo.updateMaterial(id, data);

  Future<void> deleteMaterial(String id) async => _repo.deleteMaterial(id);

  // 🔹 NEW for LibraryScreen
  Stream<List<MaterialModel>> getPendingMaterialsStream() =>
      _repo.getPendingMaterialsStream();

  Stream<List<MaterialModel>> getPublishedMaterialsStream() =>
      _repo.getPublishedMaterialsStream();

  Future<void> approveMaterial(String id) => _repo.approveMaterial(id);
}

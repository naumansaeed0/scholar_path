// lib/repositories/material_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/models/material_model.dart';

class MaterialRepository {
  final CollectionReference _materials =
  FirebaseFirestore.instance.collection('materials');
  final Box<MaterialModel> _materialBox = Hive.box<MaterialModel>('materials');

  /// Get material by ID using a "stale-while-revalidate" strategy.
  MaterialModel? getMaterialById(String id) {
    // 1. "Stale": Return cached data immediately.
    final cachedMaterial = _materialBox.get(id);

    // 2. "Revalidate": Start a background fetch to update the cache.
    _fetchAndUpdateCache(id);

    return cachedMaterial;
  }

  /// Private helper to fetch from Firebase and update the cache.
  Future<void> _fetchAndUpdateCache(String id) async {
    try {
      final doc = await _materials.doc(id).get();
      if (doc.exists) {
        final material =
        MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _materialBox.put(id, material);
      }
    } on FirebaseException catch (e) {
      print("❌ MaterialRepository - _fetchAndUpdateCache Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Add new material
  Future<void> addMaterial(MaterialModel material) async {
    try {
      await _materials.doc(material.id).set(material.toMap());
      await _materialBox.put(material.id, material);
    } on FirebaseException catch (e) {
      print("❌ MaterialRepository - addMaterial Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Update material data
  Future<void> updateMaterial(MaterialModel material) async {
    try {
      await _materials.doc(material.id).update(material.toMap());
      await _materialBox.put(material.id, material);
    } on FirebaseException catch (e) {
      print("❌ MaterialRepository - updateMaterial Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Delete material by ID
  Future<void> deleteMaterial(String id) async {
    try {
      await _materials.doc(id).delete();
      await _materialBox.delete(id);
    } on FirebaseException catch (e) {
      print("❌ MaterialRepository - deleteMaterial Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // --- QUERY METHODS (Network Only) ---

  Future<List<MaterialModel>> getAllMaterials() async {
    try {
      final querySnapshot = await _materials.get();
      return querySnapshot.docs
          .map((doc) =>
          MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ MaterialRepository - getAllMaterials Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<MaterialModel>> getMaterialsByStudent(String studentId) async {
    try {
      final querySnapshot =
      await _materials.where('ownerStudentId', isEqualTo: studentId).get();
      return querySnapshot.docs
          .map((doc) =>
          MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ MaterialRepository - getMaterialsByStudent Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<MaterialModel>> getMaterialsByClass(String classId) async {
    try {
      final querySnapshot =
      await _materials.where('classId', isEqualTo: classId).get();
      return querySnapshot.docs
          .map((doc) =>
          MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print("❌ MaterialRepository - getMaterialsByClass Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }
}
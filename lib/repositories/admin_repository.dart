// lib/repositories/admin_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/models/admin_model.dart';

class AdminRepository {
  final CollectionReference _admins =
      FirebaseFirestore.instance.collection('admins');
  final Box<Admin> _adminBox = Hive.box<Admin>('admins');

  Admin? getAdminById(String id) {
    final cachedAdmin = _adminBox.get(id);
    _fetchAndUpdateCache(id);
    return cachedAdmin;
  }

  /// Wraps synchronous getAdminById in a Future
  Future<Admin?> getAdminByIdFuture(String id) async {
    return getAdminById(id);
  }

  /// --- ADD THIS NEW METHOD ---
  /// Fetches admin from network, bypassing cache.
  Future<Admin?> getAdminByIdFromNetwork(String id) async {
    try {
      final doc = await _admins.doc(id).get();
      if (doc.exists) {
        final admin = Admin.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _adminBox.put(id, admin); // Update cache
        return admin;
      }
      return null;
    } on FirebaseException catch (e) {
      print(
          "❌ AdminRepository - getAdminByIdFromNetwork Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return null;
    }
  }

  /// Private helper to fetch from Firebase and update the cache.
  Future<void> _fetchAndUpdateCache(String id) async {
    try {
      final doc = await _admins.doc(id).get();
      if (doc.exists) {
        final admin = Admin.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _adminBox.put(id, admin);
      }
    } on FirebaseException catch (e) {
      print(
          "❌ AdminRepository - _fetchAndUpdateCache Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Add new admin
  Future<void> addAdmin(Admin admin) async {
    try {
      await _admins.doc(admin.id).set(admin.toMap());
      await _adminBox.put(admin.id, admin);
    } on FirebaseException catch (e) {
      print(
          "❌ AdminRepository - addAdmin Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Update admin data
  Future<void> updateAdmin(Admin admin) async {
    try {
      await _admins.doc(admin.id).update(admin.toMap());
      await _adminBox.put(admin.id, admin);
    } on FirebaseException catch (e) {
      print(
          "❌ AdminRepository - updateAdmin Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Delete admin by ID
  Future<void> deleteAdmin(String id) async {
    try {
      await _admins.doc(id).delete();
      await _adminBox.delete(id);
    } on FirebaseException catch (e) {
      print(
          "❌ AdminRepository - deleteAdmin Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // --- QUERY METHODS (Network Only) ---

  Future<List<Admin>> getAllAdmins() async {
    try {
      final snap = await _admins.get();
      return snap.docs
          .map((doc) =>
              Admin.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print(
          "❌ AdminRepository - getAllAdmins Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }
}

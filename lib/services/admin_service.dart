// lib/services/admin_service.dart

import 'package:scholar_path/models/admin_model.dart';
import 'package:scholar_path/repositories/admin_repository.dart';

class AdminService {
  final AdminRepository _adminRepository;

  // Constructor for Dependency Injection
  AdminService(this._adminRepository);

  Future<void> addAdmin(Admin admin) async {
    await _adminRepository.addAdmin(admin);
  }

  /// Get admin by ID (now uses fast, synchronous cache)
  Admin? getAdmin(String id) {
    return _adminRepository.getAdminById(id);
  }

  Future<List<Admin>> getAllAdmins() async {
    return await _adminRepository.getAllAdmins();
  }

  Future<void> updateAdmin(Admin admin) async {
    await _adminRepository.updateAdmin(admin);
  }

  Future<void> deleteAdmin(String id) async {
    await _adminRepository.deleteAdmin(id);
  }
}
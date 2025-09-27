import 'package:scholar_path/models/admin_model.dart';

import '../repositories/admin_repository.dart';

class AdminService {
  final AdminRepository _adminRepository = AdminRepository();

  Future<void> addAdmin(Admin admin) async {
    await _adminRepository.addAdmin(admin);
  }

  Future<Admin?> getAdmin(String id) async {
    return await _adminRepository.getAdminById(id);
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

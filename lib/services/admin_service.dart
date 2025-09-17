import 'package:scholar_path/models/admin_model.dart';
import 'package:scholar_path/repositories/admin_repository.dart';

class AdminService {
  final AdminRepository _repo = AdminRepository();

  Future<void> addAdmin(Admin admin) async => _repo.addAdmin(admin);

  Future<Admin?> getAdmin(String id) async => _repo.getAdminById(id);

  Stream<List<Admin>> getAllAdmins() => _repo.getAllAdmins();

  Future<void> updateAdmin(String id, Map<String, dynamic> data) async =>
      _repo.updateAdmin(id, data);

  Future<void> deleteAdmin(String id) async => _repo.deleteAdmin(id);
}

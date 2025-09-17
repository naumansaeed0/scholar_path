import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/admin_model.dart';

class AdminRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addAdmin(Admin admin) async {
    await _db.collection('admins').doc(admin.id).set(admin.toMap());
  }

  Future<Admin?> getAdminById(String id) async {
    final doc = await _db.collection('admins').doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return Admin.fromMap(data, doc.id);
  }

  Stream<List<Admin>> getAllAdmins() {
    return _db.collection('admins').snapshots().map(
            (snap) => snap.docs
            .map((d) => Admin.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> updateAdmin(String id, Map<String, dynamic> updates) async {
    await _db.collection('admins').doc(id).update(updates);
  }

  Future<void> deleteAdmin(String id) async {
    await _db.collection('admins').doc(id).delete();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/admin_model.dart';

class AdminRepository {
  // Reference to the top-level 'admins' collection
  final CollectionReference _admins =
  FirebaseFirestore.instance.collection('admins');

  // -------------------------------------------------------------------
  // READ OPERATION: Find an admin by the user's Firebase Auth UID.
  // This is the function that needed the fix.
  // -------------------------------------------------------------------
  Future<Admin?> getAdminById(String uid) async {
    // We now query the collection where the field 'id' matches the provided UID.
    final querySnapshot = await _admins
        .where('id', isEqualTo: uid)
        .limit(1) // Limit to 1, as the ID should be unique
        .get();

    if (querySnapshot.docs.isEmpty) {
      // No document found where the 'id' field matches the UID
      return null;
    }

    // Since we limited to 1, we safely take the first document
    final doc = querySnapshot.docs.first;
    // The document ID (e.g., 'admin_001') is passed along with the data
    return Admin.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }
  // -------------------------------------------------------------------
  // END OF FIX
  // -------------------------------------------------------------------

  // The rest of the functions likely rely on the Document ID
  // (e.g., 'admin_001') for creation/update/delete.
  // This is a common pattern when you use descriptive IDs instead of UIDs.

  // Note: These functions assume that the Admin object contains the
  // *document ID* (e.g., 'admin_001') in its 'id' property,
  // NOT the Firebase Auth UID.

  Future<void> addAdmin(Admin admin) async {
    // Assuming admin.id holds the desired DOCUMENT ID (e.g., 'admin_001')
    await _admins.doc(admin.id).set(admin.toMap());
  }

  Future<List<Admin>> getAllAdmins() async {
    final snap = await _admins.get();
    return snap.docs
        .map((doc) => Admin.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> updateAdmin(Admin admin) async {
    // Assuming admin.id holds the desired DOCUMENT ID (e.g., 'admin_001')
    await _admins.doc(admin.id).update(admin.toMap());
  }

  Future<void> deleteAdmin(String id) async {
    // Assuming 'id' is the DOCUMENT ID (e.g., 'admin_001')
    await _admins.doc(id).delete();
  }
}
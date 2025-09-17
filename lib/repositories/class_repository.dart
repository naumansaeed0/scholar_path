import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/class_model.dart';

class ClassRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addClass(ClassModel classModel) async {
    await _db.collection('classes').doc(classModel.id).set(classModel.toMap());
  }

  Future<ClassModel?> getClassById(String id) async {
    final doc = await _db.collection('classes').doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return ClassModel.fromMap(data, doc.id);
  }

  Stream<List<ClassModel>> getAllClasses() {
    return _db.collection('classes').snapshots().map(
            (snap) => snap.docs
            .map((d) => ClassModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> updateClass(String id, Map<String, dynamic> updates) async {
    await _db.collection('classes').doc(id).update(updates);
  }

  Future<void> deleteClass(String id) async {
    await _db.collection('classes').doc(id).delete();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_model.dart';

class ClassRepository {
  final CollectionReference _classes =
  FirebaseFirestore.instance.collection('classes');

  Future<void> addClass(ClassModel classModel) async {
    await _classes.doc(classModel.id).set(classModel.toMap());
  }

  Future<ClassModel?> getClassById(String id) async {
    final doc = await _classes.doc(id).get();
    if (!doc.exists) return null;
    return ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<List<ClassModel>> getAllClasses() async {
    final snap = await _classes.where('archived', isEqualTo: false).get();
    return snap.docs
        .map((doc) => ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<ClassModel>> getClassesByTeacher(String teacherId) async {
    final snap = await _classes
        .where('teacherId', isEqualTo: teacherId)
        .where('archived', isEqualTo: false)
        .get();
    return snap.docs
        .map((doc) => ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<ClassModel>> getClassesByStudent(String studentId) async {
    final snap = await _classes
        .where('studentIds', arrayContains: studentId)
        .where('archived', isEqualTo: false)
        .get();
    return snap.docs
        .map((doc) => ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> updateClass(ClassModel classModel) async {
    await _classes.doc(classModel.id).update(classModel.toMap());
  }

  Future<void> deleteClass(String id) async {
    await _classes.doc(id).update({'archived': true});
  }
}

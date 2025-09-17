import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/repositories/class_repository.dart';

class ClassService {
  final ClassRepository _repo = ClassRepository();

  Future<void> addClass(ClassModel classModel) async => _repo.addClass(classModel);

  Future<ClassModel?> getClass(String id) async => _repo.getClassById(id);

  Stream<List<ClassModel>> getAllClasses() => _repo.getAllClasses();

  Future<void> updateClass(String id, Map<String, dynamic> data) async =>
      _repo.updateClass(id, data);

  Future<void> deleteClass(String id) async => _repo.deleteClass(id);
}

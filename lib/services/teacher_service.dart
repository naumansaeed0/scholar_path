import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/repositories/teacher_repository.dart';

class TeacherService {
  final TeacherRepository _repo = TeacherRepository();

  Future<void> addTeacher(Teacher teacher) async => _repo.addTeacher(teacher);

  Future<Teacher?> getTeacher(String id) async => _repo.getTeacherById(id);

  Stream<List<Teacher>> getAllTeachers() => _repo.getAllTeachers();

  Future<void> updateTeacher(String id, Map<String, dynamic> data) async =>
      _repo.updateTeacher(id, data);

  Future<void> deleteTeacher(String id) async => _repo.deleteTeacher(id);
}

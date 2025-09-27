 import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/repositories/student_repository.dart';

class StudentService {
  final StudentRepository _repo = StudentRepository();

  Future<void> addStudent(Student student) async => _repo.addStudent(student);

  Future<Student?> getStudent(String id) async => _repo.getStudentById(id);

  Stream<List<Student>> getAllStudents() => _repo.getAllStudents();

  Future<void> updateStudent(String id, Map<String, dynamic> data) async =>
      _repo.updateStudent(id, data);

  Future<void> deleteStudent(String id) async => _repo.deleteStudent(id);
}

import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/repositories/semester_repository.dart';

class SemesterService {
  final SemesterRepository _repo = SemesterRepository();

  Future<void> addSemester(Semester semester) async => _repo.addSemester(semester);

  Future<Semester?> getSemester(String id) async => _repo.getSemesterById(id);

  Stream<List<Semester>> getAllSemesters() => _repo.getAllSemesters();

  Future<void> updateSemester(String id, Map<String, dynamic> data) async =>
      _repo.updateSemester(id, data);

  Future<void> deleteSemester(String id) async => _repo.deleteSemester(id);
}

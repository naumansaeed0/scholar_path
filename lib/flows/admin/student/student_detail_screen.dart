import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/class_service.dart';

@RoutePage()
class StudentDetailScreen extends StatefulWidget {
  final String studentId;
  
  const StudentDetailScreen({
    super.key,
    @PathParam('studentId') required this.studentId,
  });

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  final StudentService _studentService = StudentService();
  final SemesterService _semesterService = SemesterService();
  final ClassService _classService = ClassService();

  Student? _student;
  Semester? _semester;
  List<ClassModel> _classes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    try {
      final student = await _studentService.getStudentById(widget.studentId);
      if (student != null) {
        setState(() => _student = student);
        
        // Load semester data
        if (student.semesterId.isNotEmpty) {
          final semester = await _semesterService.getSemester(student.semesterId);
          setState(() => _semester = semester);
        }
        
        // Load classes data
        final List<ClassModel> classes = [];
        for (final classId in student.classIds) {
          final classModel = await _classService.getClass(classId);
          if (classModel != null) {
            classes.add(classModel);
          }
        }
        setState(() => _classes = classes);
      }
    } catch (e) {
      debugPrint("Error loading student data: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Details"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.router.push(EditStudentRoute(studentId: widget.studentId));
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _student == null
              ? const Center(child: Text("Student not found"))
              : RefreshIndicator(
                  onRefresh: _loadStudentData,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppConstants.screenPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProfileCard(),
                        const SizedBox(height: AppConstants.mediumSpacing),
                        _buildSemesterCard(),
                        const SizedBox(height: AppConstants.mediumSpacing),
                        _buildClassesCard(),
                        const SizedBox(height: AppConstants.mediumSpacing),
                        _buildInfoCard(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildProfileCard() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary.withOpacity(0.2),
              child: Icon(
                Icons.person,
                size: 50,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              _student!.name,
              style: AppFonts.headlineMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              _student!.email,
              style: AppFonts.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.itemSpacing,
                vertical: AppConstants.smallSpacing,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              child: Text(
                _student!.role.toUpperCase(),
                style: AppFonts.bodyMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSemesterCard() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.school, color: AppColors.primary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "Current Semester",
                  style: AppFonts.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            if (_semester != null) ...[
              Text(
                _semester!.name,
                style: AppFonts.bodyLarge.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppConstants.smallSpacing),
              Text(
                "${_formatDate(_semester!.startDate)} - ${_formatDate(_semester!.endDate)}",
                style: AppFonts.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ] else ...[
              Text(
                "No semester assigned",
                style: AppFonts.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildClassesCard() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.class_, color: AppColors.primary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "Enrolled Classes",
                  style: AppFonts.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            if (_classes.isNotEmpty) ...[
              ...(_classes.map((classModel) => Padding(
                    padding: const EdgeInsets.only(bottom: AppConstants.smallSpacing),
                    child: Container(
                      padding: const EdgeInsets.all(AppConstants.itemSpacing),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.book, color: AppColors.primary),
                          const SizedBox(width: AppConstants.smallSpacing),
                          Expanded(
                            child: Text(
                              classModel.name,
                              style: AppFonts.bodyMedium.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            "${classModel.studentIds.length} students",
                            style: AppFonts.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ))),
            ] else ...[
              Text(
                "No classes enrolled",
                style: AppFonts.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: AppColors.primary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "Additional Information",
                  style: AppFonts.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            _buildInfoRow("Joined Date", _formatDate(_student!.joinedAt)),
            _buildInfoRow("Student ID", _student!.id),
            _buildInfoRow("Status", _student!.archived ? "Archived" : "Active"),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.smallSpacing),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppFonts.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppFonts.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }
}

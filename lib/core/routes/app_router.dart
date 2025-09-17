import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/user_file.dart';

// Admin Screens
import 'package:scholar_path/screens/admin/ApproveUser/ApproveUsersScreen.dart';
import 'package:scholar_path/screens/admin/SystemSetting/SystemSettingsScreen.dart';
import 'package:scholar_path/screens/admin/add_teacher_screen.dart';
import 'package:scholar_path/screens/admin/class/add_class_screen.dart';
import 'package:scholar_path/screens/admin/class/class_list_screen.dart';
import 'package:scholar_path/screens/admin/dashbord/admin_dashboard_screen.dart';
import 'package:scholar_path/screens/admin/login/admin_login_screen.dart';
import 'package:scholar_path/screens/admin/semester/add_semester_screen.dart';
import 'package:scholar_path/screens/admin/semester/semester_list_screen.dart';
import 'package:scholar_path/screens/admin/student_list_screen.dart';
import 'package:scholar_path/screens/admin/teacher_list_screen.dart';

// Auth & Dashboard
import 'package:scholar_path/screens/auth/login_screen.dart';
import 'package:scholar_path/screens/auth/signup_screen.dart';
import 'package:scholar_path/screens/auth/reset_password_screen.dart';
import 'package:scholar_path/screens/dashboard/dashboard_screens/dashboard_screen.dart';
import 'package:scholar_path/screens/dashboard/quiz/quiz_list_screen.dart';
import 'package:scholar_path/screens/dashboard/quiz/quiz_question_screen.dart';
import 'package:scholar_path/screens/dashboard/quiz/quiz_result_screen.dart';
import 'package:scholar_path/screens/profile_screens/settings/settings_screen.dart';

// Study Materials
import 'package:scholar_path/screens/study_materials/material_viewer_screen.dart';
import 'package:scholar_path/screens/study_materials/upload_material_screen.dart';
import 'package:scholar_path/screens/teacher/auth/teacher_login_screen.dart';

// Teacher Screens
import 'package:scholar_path/screens/teacher/auth/teacher_login_screen.dart';
import 'package:scholar_path/screens/teacher/dashboard/teacher_dashboard_screen.dart';
import 'package:scholar_path/screens/teacher/materials/add_material_screen.dart';
import 'package:scholar_path/screens/teacher/quizzes/add_quiz_screen.dart';
import 'package:scholar_path/screens/teacher/students/add_student_screen.dart';
import 'package:scholar_path/screens/teacher/students/student_list_screen.dart' hide StudentListScreen;
import 'package:scholar_path/screens/teacher/materials/material_list_screen.dart';
import 'package:scholar_path/screens/teacher/quizzes/quiz_list_teacher_screen.dart';
import 'package:scholar_path/screens/teacher/library/library_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    // Auth
    AutoRoute(page: LoginRoute.page),
    AutoRoute(page: SignupRoute.page),
    AutoRoute(page: ResetPasswordRoute.page),

    // User Dashboard
    AutoRoute(page: DashboardRoute.page),
    AutoRoute(page: UploadMaterialRoute.page),
    AutoRoute(page: MaterialViewerRoute.page),
    AutoRoute(page: QuizQuestionRoute.page),
    AutoRoute(page: QuizResultRoute.page),
    AutoRoute(page: SettingsRoute.page),

    // Admin
    AutoRoute(page: AdminLoginRoute.page),
    AutoRoute(page: AdminDashboardRoute.page),
    AutoRoute(page: ClassListRoute.page),
    AutoRoute(page: AddClassRoute.page),
    AutoRoute(page: SemesterListRoute.page),
    AutoRoute(page: AddSemesterRoute.page),
    AutoRoute(page: TeacherListRoute.page),
    AutoRoute(page: AddTeacherRoute.page),
    AutoRoute(page: StudentListRoute.page),
    AutoRoute(page: ApproveUsersRoute.page),
    AutoRoute(page: SystemSettingsRoute.page),

    // Teacher
    AutoRoute(page: TeacherLoginRoute.page,initial: true),
    AutoRoute(page: TeacherDashboardRoute.page),
    AutoRoute(page: StudentListTeacherRoute.page),
    AutoRoute(page: MaterialListRoute.page),
    AutoRoute(page: QuizListTeacherRoute.page),
    AutoRoute(page: LibraryRoute.page),
  ];
}

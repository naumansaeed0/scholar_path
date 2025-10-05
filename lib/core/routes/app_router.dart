import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
// ---------------- COMMON ----------------
import 'package:scholar_path/flows/common/splash_screen.dart';
import 'package:scholar_path/flows/common/onboarding_screen.dart';
import 'package:scholar_path/flows/common/role_selection_screen.dart';

// ---------------- ADMIN ----------------
import 'package:scholar_path/flows/admin/settings/admin_settings_screen.dart';
import 'package:scholar_path/flows/admin/teacher/add_teacher_screen.dart';
import 'package:scholar_path/flows/admin/class/add_class_screen.dart';
import 'package:scholar_path/flows/admin/class/class_list_screen.dart';
import 'package:scholar_path/flows/admin/dashboard/admin_dashboard_screen.dart';
import 'package:scholar_path/flows/admin/auth/admin_login_screen.dart';
import 'package:scholar_path/flows/admin/semester/add_semester_screen.dart';
import 'package:scholar_path/flows/admin/semester/semester_list_screen.dart';
import 'package:scholar_path/flows/admin/student/student_list_screen.dart';
import 'package:scholar_path/flows/admin/student/student_detail_screen.dart';
import 'package:scholar_path/flows/admin/student/edit_student_screen.dart';
import 'package:scholar_path/flows/admin/teacher/teacher_list_screen.dart';

// ---------------- STUDENT ----------------
import 'package:scholar_path/flows/student/classes/student_class_list_screen.dart';
import 'package:scholar_path/flows/student/classes/student_class_detail_screen.dart';
import 'package:scholar_path/flows/student/dashboard/profile/profile_screen.dart';
import 'package:scholar_path/flows/student/materials/student_material_list_screen.dart';
import 'package:scholar_path/flows/student/quizzes/student_quiz_list_screen.dart';
// import 'package:scholar_path/flows/student/settings/student_settings_screen.dart';

// ---------------- STUDENT AUTH ----------------
import 'package:scholar_path/flows/student/auth/login_screen.dart';
import 'package:scholar_path/flows/student/auth/signup_screen.dart';
import 'package:scholar_path/flows/student/auth/reset_password_screen.dart';
import 'package:scholar_path/flows/student/dashboard/dashboard_screen/dashboard_screen.dart';
import 'package:scholar_path/flows/student/quizzes/quiz_question_screen.dart';
import 'package:scholar_path/flows/student/quizzes/quiz_result_screen.dart';
import 'package:scholar_path/flows/student/study_materials/material_viewer_screen.dart';
import 'package:scholar_path/flows/student/study_materials/upload_material_screen.dart';

// ---------------- TEACHER ----------------
import 'package:scholar_path/flows/teacher/auth/teacher_login_screen.dart';
import 'package:scholar_path/flows/teacher/dashboard/teacher_dashboard_screen.dart';
import 'package:scholar_path/flows/teacher/classes/teacher_class_list_screen.dart';
import 'package:scholar_path/flows/teacher/classes/teacher_class_detail_screen.dart';
import 'package:scholar_path/flows/teacher/performance/student_performance_screen.dart';
import 'package:scholar_path/flows/teacher/settings/teacher_settings_screen.dart';
import 'package:scholar_path/flows/teacher/students/add_student_screen.dart';
import 'package:scholar_path/flows/teacher/students/student_list_screen.dart';
import 'package:scholar_path/flows/teacher/materials/add_material_screen.dart';
import 'package:scholar_path/flows/teacher/materials/material_list_screen.dart';
import 'package:scholar_path/flows/teacher/quizzes/add_quiz_screen.dart';
import 'package:scholar_path/flows/teacher/quizzes/quiz_list_teacher_screen.dart';
import 'package:scholar_path/flows/teacher/quizzes/teacher_quiz_detail_screen.dart';
import 'package:scholar_path/flows/teacher/notifications/teacher_notifications_screen.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/quiz_model.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    // ---------------- CORE FLOW ----------------
    AutoRoute(page: SplashRoute.page, initial: true),
    AutoRoute(page: OnboardingRoute.page),
    AutoRoute(page: RoleSelectionRoute.page),
    // ---------------- ADMIN ONLY ----------------
    AutoRoute(page: AdminLoginRoute.page, ),
    AutoRoute(page: AdminDashboardRoute.page),
    AutoRoute(page: ClassListRoute.page),
    AutoRoute(page: AddClassRoute.page),
    AutoRoute(page: SemesterListRoute.page),
    AutoRoute(page: AddSemesterRoute.page),
    AutoRoute(page: TeacherListRoute.page),
    AutoRoute(page: AddTeacherRoute.page),
    AutoRoute(page: StudentListRoute.page),
    AutoRoute(page: StudentDetailRoute.page),
    AutoRoute(page: EditStudentRoute.page),
    AutoRoute(page: AdminSettingsRoute.page),

    // ---------------- STUDENT ----------------
    AutoRoute(page: DashboardRoute.page,),
    AutoRoute(page: StudentLoginRoute.page),
    AutoRoute(page: StudentSignupRoute.page),
    AutoRoute(page: ResetPasswordRoute.page),
    AutoRoute(page: UploadMaterialRoute.page),
    AutoRoute(page: MaterialViewerRoute.page),
    AutoRoute(page: QuizQuestionRoute.page),
    AutoRoute(page: QuizResultRoute.page),
    AutoRoute(page: StudentClassListRoute.page),
    AutoRoute(page: StudentClassDetailRoute.page),
    AutoRoute(page: StudentMaterialListRoute.page),
    AutoRoute(page: StudentQuizListRoute.page),
    // Student settings are handled via dashboard Profile tab; route removed

    // ---------------- TEACHER ----------------
    AutoRoute(page: TeacherLoginRoute.page),
    AutoRoute(page: TeacherDashboardRoute.page),
    AutoRoute(page: TeacherClassListRoute.page),
    AutoRoute(page: TeacherClassDetailRoute.page),
    AutoRoute(page: TeacherSettingsRoute.page),
    AutoRoute(page: AddStudentRoute.page),
    AutoRoute(page: StudentListTeacherRoute.page),
    AutoRoute(page: AddMaterialRoute.page),
    AutoRoute(page: MaterialListRoute.page),
    AutoRoute(page: AddQuizRoute.page),
    AutoRoute(page: QuizListTeacherRoute.page),
    AutoRoute(page: TeacherQuizDetailRoute.page),
    AutoRoute(page: StudentPerformanceRoute.page),
    AutoRoute(page: TeacherNotificationsRoute.page),
  ];
}

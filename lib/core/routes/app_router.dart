// lib/core/routes/app_router.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/flows/student/quizzes/student_quiz_list_screen.dart';
import 'package:scholar_path/models/material_model.dart';

// --- (All your screen imports) ---
import 'package:scholar_path/flows/common/splash_screen.dart';
import 'package:scholar_path/flows/common/onboarding_screen.dart';
import 'package:scholar_path/flows/common/role_selection_screen.dart';
import 'package:scholar_path/flows/auth/admin_login_screen.dart';
import 'package:scholar_path/flows/auth/student_login_screen.dart';
import 'package:scholar_path/flows/auth/student_signup_screen.dart';
import 'package:scholar_path/flows/auth/student_reset_password_screen.dart';
import 'package:scholar_path/flows/auth/teacher_login_screen.dart';
import 'package:scholar_path/flows/student/dashboard_screen/dashboard_screen.dart';
import 'package:scholar_path/flows/student/home/home_screen.dart';
import 'package:scholar_path/flows/student/profile/profile_screen.dart';
import 'package:scholar_path/flows/student/planner/planner_screen.dart';
import 'package:scholar_path/flows/student/classes/student_class_list_screen.dart';
import 'package:scholar_path/flows/student/classes/student_class_detail_screen.dart';
import 'package:scholar_path/flows/student/materials/student_material_list_screen.dart';
import 'package:scholar_path/flows/student/study_materials/material_viewer_screen.dart';
import 'package:scholar_path/flows/student/study_materials/upload_material_screen.dart';
import 'package:scholar_path/flows/student/quizzes/student_quiz_list_screen.dart' hide StudentQuizListScreen;
import 'package:scholar_path/flows/student/quizzes/quiz_question_screen.dart';
import 'package:scholar_path/flows/student/quizzes/quiz_result_screen.dart';
import 'package:scholar_path/flows/admin/dashboard/admin_dashboard_screen.dart';
import 'package:scholar_path/flows/admin/settings/admin_settings_screen.dart';
import 'package:scholar_path/flows/admin/class/add_class_screen.dart';
import 'package:scholar_path/flows/admin/class/class_list_screen.dart';
import 'package:scholar_path/flows/admin/semester/add_semester_screen.dart';
import 'package:scholar_path/flows/admin/semester/semester_list_screen.dart';
import 'package:scholar_path/flows/admin/student/student_list_screen.dart';
import 'package:scholar_path/flows/admin/student/student_detail_screen.dart';
import 'package:scholar_path/flows/admin/student/edit_student_screen.dart';
import 'package:scholar_path/flows/admin/teacher/add_teacher_screen.dart';
import 'package:scholar_path/flows/admin/teacher/teacher_list_screen.dart';
import 'package:scholar_path/flows/teacher/dashboard/teacher_dashboard_screen.dart';
import 'package:scholar_path/flows/teacher/settings/teacher_settings_screen.dart';
import 'package:scholar_path/flows/teacher/classes/teacher_class_list_screen.dart';
import 'package:scholar_path/flows/teacher/classes/teacher_class_detail_screen.dart';
import 'package:scholar_path/flows/teacher/materials/add_material_screen.dart';
import 'package:scholar_path/flows/teacher/materials/material_list_screen.dart';
import 'package:scholar_path/flows/teacher/notifications/teacher_notifications_screen.dart';
import 'package:scholar_path/flows/teacher/performance/student_performance_screen.dart';
import 'package:scholar_path/flows/teacher/quizzes/add_quiz_screen.dart';
import 'package:scholar_path/flows/teacher/quizzes/quiz_list_teacher_screen.dart';
import 'package:scholar_path/flows/teacher/quizzes/teacher_quiz_detail_screen.dart';
import 'package:scholar_path/flows/teacher/students/add_student_screen.dart';
import 'package:scholar_path/flows/teacher/students/student_list_screen.dart';

part 'app_router.gr.dart'; // This links to the generated file
@AutoRouterConfig(
  replaceInRouteName: 'Screen,Route',
)
class AppRouter extends RootStackRouter {

  // Removed the guard instances

  @override
  List<AutoRoute> get routes => [

    // --- COMMON & AUTH FLOW ---
    AutoRoute(page: SplashRoute.page, initial: true, path: '/splash'),
    AutoRoute(page: OnboardingRoute.page, path: '/onboarding'),
    AutoRoute(page: RoleSelectionRoute.page, path: '/select-role'),
    AutoRoute(page: AdminLoginRoute.page, path: '/login/admin'),
    AutoRoute(page: TeacherLoginRoute.page, path: '/login/teacher'),
    AutoRoute(page: StudentLoginRoute.page, path: '/login/student'),
    AutoRoute(page: StudentSignupRoute.page, path: '/signup/student'),
    AutoRoute(page: ResetPasswordRoute.page, path: '/reset-password'),

    // --- STUDENT FLOW ---
    AutoRoute(
      page: DashboardRoute.page,
      path: '/student',
      // guards: [studentGuard], // <-- REMOVED
      children: [
        AutoRoute(page: HomeRoute.page, path: 'home', initial: true),
        AutoRoute(page: StudentMaterialListRoute.page, path: 'materials'),
        AutoRoute(page: StudentQuizListRoute.page, path: 'quizzes'),
        AutoRoute(page: PlannerRoute.page, path: 'planner'),
        AutoRoute(page: ProfileRoute.page, path: 'profile'),
      ],
    ),
    AutoRoute(page: StudentClassListRoute.page, path: '/student/classes'),
    AutoRoute(page: StudentClassDetailRoute.page, path: '/student/class/:classId'),
    AutoRoute(page: UploadMaterialRoute.page, path: '/student/materials/upload'),
    AutoRoute(page: MaterialViewerRoute.page, path: '/student/materials/view'),
    AutoRoute(page: QuizQuestionRoute.page, path: '/student/quiz/:quizId'),
    AutoRoute(page: QuizResultRoute.page, path: '/student/quiz/:quizId/result'),

    // --- TEACHER FLOW ---
    AutoRoute(page: TeacherDashboardRoute.page, path: '/teacher'),
    AutoRoute(page: TeacherClassListRoute.page, path: '/teacher/classes'),
    AutoRoute(page: TeacherClassDetailRoute.page, path: '/teacher/class/:classId'),
    AutoRoute(page: StudentListTeacherRoute.page, path: '/teacher/students'),
    AutoRoute(page: AddStudentRoute.page, path: '/teacher/students/add'),
    AutoRoute(page: MaterialListRoute.page, path: '/teacher/materials'),
    AutoRoute(page: AddMaterialRoute.page, path: '/teacher/materials/add'),
    AutoRoute(page: QuizListTeacherRoute.page, path: '/teacher/quizzes'),
    AutoRoute(page: AddQuizRoute.page, path: '/teacher/quizzes/add'),
    AutoRoute(page: TeacherQuizDetailRoute.page, path: '/teacher/quiz/:quizId'),
    AutoRoute(page: StudentPerformanceRoute.page, path: '/teacher/performance'),
    AutoRoute(page: TeacherNotificationsRoute.page, path: '/teacher/notifications'),
    AutoRoute(page: TeacherSettingsRoute.page, path: '/teacher/settings'),

    // --- ADMIN FLOW ---
    AutoRoute(page: AdminDashboardRoute.page, path: '/admin'),
    AutoRoute(page: AdminSettingsRoute.page, path: '/admin/settings'),
    AutoRoute(page: ClassListRoute.page, path: '/admin/classes'),
    AutoRoute(page: AddClassRoute.page, path: '/admin/classes/add'),
    AutoRoute(page: SemesterListRoute.page, path: '/admin/semesters'),
    AutoRoute(page: AddSemesterRoute.page, path: '/admin/semesters/add'),
    AutoRoute(page: StudentListRoute.page, path: '/admin/students'),
    AutoRoute(page: StudentDetailRoute.page, path: '/admin/student/:studentId'),
    AutoRoute(page: EditStudentRoute.page, path: '/admin/student/:studentId/edit'),
    AutoRoute(page: TeacherListRoute.page, path: '/admin/teachers'),
    AutoRoute(page: AddTeacherRoute.page, path: '/admin/teachers/add'),
  ];
}
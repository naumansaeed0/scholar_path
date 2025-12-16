// lib/main.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/auth/auth_view_model.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/flows/teacher/view_models/teacher_dashboard_view_model.dart';

// --- MODELS (for Hive) ---
import 'package:scholar_path/models/admin_model.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/question_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/quiz_result.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/study_task_model.dart';
import 'package:scholar_path/models/teacher_model.dart';

// --- ADAPTERS (for Hive) ---
// (Ensure path is 'models/adapters/...')
import 'package:scholar_path/models/adapters/admin_adapter.dart';
import 'package:scholar_path/models/adapters/class_model_adapter.dart';
import 'package:scholar_path/models/adapters/material_model_adapter.dart';
import 'package:scholar_path/models/adapters/question_model_adapter.dart';
import 'package:scholar_path/models/adapters/quiz_model_adapter.dart';
import 'package:scholar_path/models/adapters/quiz_question_adapter.dart';
import 'package:scholar_path/models/adapters/quiz_result_adapter.dart';
import 'package:scholar_path/models/adapters/semester_adapter.dart';
import 'package:scholar_path/models/adapters/student_adapter.dart';
import 'package:scholar_path/models/adapters/study_task_adapter.dart';
import 'package:scholar_path/models/adapters/teacher_adapter.dart';

// --- REPOSITORIES ---
import 'package:scholar_path/repositories/admin_repository.dart';
import 'package:scholar_path/repositories/class_repository.dart';
import 'package:scholar_path/repositories/material_repository.dart';
import 'package:scholar_path/repositories/quiz_repository.dart';
import 'package:scholar_path/repositories/quiz_result_repository.dart';
import 'package:scholar_path/repositories/semester_repository.dart';
import 'package:scholar_path/repositories/student_repository.dart';
import 'package:scholar_path/repositories/task_repository.dart';
import 'package:scholar_path/repositories/teacher_repository.dart';

// --- SERVICES ---
import 'package:scholar_path/services/admin_service.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/generate_quiz_service.dart';
import 'package:scholar_path/services/google_drive_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/quiz_result_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/task_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // --- HIVE INITIALIZATION ---
  await Hive.initFlutter();

  // --- 1. REGISTER ALL ADAPTERS ---
  Hive.registerAdapter(AdminAdapter());
  Hive.registerAdapter(StudentAdapter());
  Hive.registerAdapter(TeacherAdapter());
  Hive.registerAdapter(ClassModelAdapter());
  Hive.registerAdapter(MaterialModelAdapter());
  Hive.registerAdapter(QuestionModelAdapter());
  Hive.registerAdapter(QuizQuestionAdapter());
  Hive.registerAdapter(QuizModelAdapter());
  Hive.registerAdapter(QuizResultAdapter());
  Hive.registerAdapter(SemesterAdapter());
  Hive.registerAdapter(StudyTaskAdapter());
  // ------------------------------------

  // --- 2. OPEN ALL BOXES ---
  await Hive.openBox('settings');
  await Hive.openBox<Admin>('admins');
  await Hive.openBox<Student>('students');
  await Hive.openBox<Teacher>('teachers');
  await Hive.openBox<ClassModel>('classes');
  await Hive.openBox<MaterialModel>('materials');
  await Hive.openBox<QuestionModel>('questions');
  await Hive.openBox<QuizModel>('quizzes');
  await Hive.openBox<QuizResult>('quiz_results');
  await Hive.openBox<Semester>('semesters');
  await Hive.openBox<StudyTask>('study_tasks');
  // -------------------------

  final themeService = ThemeService();
  await themeService.initialize();

  runApp(
    MyApp(themeService: themeService),
  );
}

class MyApp extends StatelessWidget {
  final ThemeService themeService;
  // --- Create and store the router instance ---
  final AppRouter _appRouter;

  MyApp({super.key, required this.themeService}) : _appRouter = AppRouter(); // Initialize it

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // --- CORE SERVICES ---
        ChangeNotifierProvider.value(value: themeService),

        // --- REPOSITORIES (Data Layer) ---
        Provider<AdminRepository>(create: (_) => AdminRepository()),
        Provider<ClassRepository>(create: (_) => ClassRepository()),
        Provider<MaterialRepository>(create: (_) => MaterialRepository()),
        Provider<QuizRepository>(create: (_) => QuizRepository()),
        Provider<QuizResultRepository>(create: (_) => QuizResultRepository()),
        Provider<SemesterRepository>(create: (_) => SemesterRepository()),
        Provider<StudentRepository>(create: (_) => StudentRepository()),
        Provider<TaskRepository>(create: (_) => TaskRepository()),
        Provider<TeacherRepository>(create: (_) => TeacherRepository()),

        // --- SERVICES (Business Logic Layer) ---
        Provider<AdminService>(
          create: (context) => AdminService(context.read<AdminRepository>()),
        ),
        Provider<ClassService>(
          create: (context) => ClassService(context.read<ClassRepository>()),
        ),
        Provider<MaterialService>(
          create: (context) => MaterialService(context.read<MaterialRepository>()),
        ),
        Provider<QuizResultService>(
          create: (context) => QuizResultService(context.read<QuizResultRepository>()),
        ),
        Provider<QuizService>(
          create: (context) => QuizService(context.read<QuizRepository>()),
        ),
        Provider<SemesterService>(
          create: (context) => SemesterService(context.read<SemesterRepository>()),
        ),
        Provider<StudentService>(
          create: (context) => StudentService(context.read<StudentRepository>()),
        ),
        Provider<TaskService>(
          create: (context) => TaskService(context.read<TaskRepository>()),
        ),
        Provider<TeacherService>(
          create: (context) => TeacherService(context.read<TeacherRepository>()),
        ),
        Provider<GenerateQuizService>(create: (_) => GenerateQuizService()),
        Provider<GoogleDriveService>(
          create: (context) => GoogleDriveService(context.read<MaterialRepository>()),
        ),
        ChangeNotifierProvider<AuthService>(
          create: (context) => AuthService(
            context.read<AdminRepository>(),
            context.read<StudentRepository>(),
            context.read<TeacherRepository>(),
          ),
        ),

        // --- VIEW MODELS ---
        ChangeNotifierProvider<AuthViewModel>(
          create: (context) => AuthViewModel(context.read<AuthService>()),
        ),
        ChangeNotifierProvider<DashboardViewModel>(
          create: (context) => DashboardViewModel(
            context.read<StudentService>(),
            context.read<MaterialService>(),
            context.read<QuizService>(),
            context.read<TaskService>(),
            context.read<QuizResultService>(),

          ),
        ),

        ChangeNotifierProvider<TeacherDashboardViewModel>(
          create: (context) => TeacherDashboardViewModel(
            context.read<ClassService>(),
            context.read<StudentService>(),
            context.read<QuizService>(),
            context.read<QuizResultService>(),
          ),
        ),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, child) {
          return MaterialApp.router(
            title: AppConstants.defaultAppTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeService.currentThemeMode,

            // --- This is the correct syntax for your auto_route version ---
            routerConfig: _appRouter.config(),
            // -----------------------------------------------------------
          );
        },
      ),
    );
  }
}
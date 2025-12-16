// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AddClassScreen]
class AddClassRoute extends PageRouteInfo<void> {
  const AddClassRoute({List<PageRouteInfo>? children})
      : super(AddClassRoute.name, initialChildren: children);

  static const String name = 'AddClassRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AddClassScreen();
    },
  );
}

/// generated route for
/// [AddMaterialScreen]
class AddMaterialRoute extends PageRouteInfo<AddMaterialRouteArgs> {
  AddMaterialRoute({
    Key? key,
    String? materialId,
    String? classId,
    List<PageRouteInfo>? children,
  }) : super(
          AddMaterialRoute.name,
          args: AddMaterialRouteArgs(
            key: key,
            materialId: materialId,
            classId: classId,
          ),
          initialChildren: children,
        );

  static const String name = 'AddMaterialRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddMaterialRouteArgs>(
        orElse: () => const AddMaterialRouteArgs(),
      );
      return AddMaterialScreen(
        key: args.key,
        materialId: args.materialId,
        classId: args.classId,
      );
    },
  );
}

class AddMaterialRouteArgs {
  const AddMaterialRouteArgs({this.key, this.materialId, this.classId});

  final Key? key;

  final String? materialId;

  final String? classId;

  @override
  String toString() {
    return 'AddMaterialRouteArgs{key: $key, materialId: $materialId, classId: $classId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddMaterialRouteArgs) return false;
    return key == other.key &&
        materialId == other.materialId &&
        classId == other.classId;
  }

  @override
  int get hashCode => key.hashCode ^ materialId.hashCode ^ classId.hashCode;
}

/// generated route for
/// [AddQuizScreen]
class AddQuizRoute extends PageRouteInfo<AddQuizRouteArgs> {
  AddQuizRoute({
    Key? key,
    String? quizId,
    String? classId,
    List<PageRouteInfo>? children,
  }) : super(
          AddQuizRoute.name,
          args: AddQuizRouteArgs(key: key, quizId: quizId, classId: classId),
          initialChildren: children,
        );

  static const String name = 'AddQuizRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddQuizRouteArgs>(
        orElse: () => const AddQuizRouteArgs(),
      );
      return AddQuizScreen(
        key: args.key,
        quizId: args.quizId,
        classId: args.classId,
      );
    },
  );
}

class AddQuizRouteArgs {
  const AddQuizRouteArgs({this.key, this.quizId, this.classId});

  final Key? key;

  final String? quizId;

  final String? classId;

  @override
  String toString() {
    return 'AddQuizRouteArgs{key: $key, quizId: $quizId, classId: $classId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddQuizRouteArgs) return false;
    return key == other.key &&
        quizId == other.quizId &&
        classId == other.classId;
  }

  @override
  int get hashCode => key.hashCode ^ quizId.hashCode ^ classId.hashCode;
}

/// generated route for
/// [AddSemesterScreen]
class AddSemesterRoute extends PageRouteInfo<void> {
  const AddSemesterRoute({List<PageRouteInfo>? children})
      : super(AddSemesterRoute.name, initialChildren: children);

  static const String name = 'AddSemesterRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AddSemesterScreen();
    },
  );
}

/// generated route for
/// [AddStudentScreen]
class AddStudentRoute extends PageRouteInfo<AddStudentRouteArgs> {
  AddStudentRoute({Key? key, String? studentId, List<PageRouteInfo>? children})
      : super(
          AddStudentRoute.name,
          args: AddStudentRouteArgs(key: key, studentId: studentId),
          initialChildren: children,
        );

  static const String name = 'AddStudentRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddStudentRouteArgs>(
        orElse: () => const AddStudentRouteArgs(),
      );
      return AddStudentScreen(key: args.key,);
    },
  );
}

class AddStudentRouteArgs {
  const AddStudentRouteArgs({this.key, this.studentId});

  final Key? key;

  final String? studentId;

  @override
  String toString() {
    return 'AddStudentRouteArgs{key: $key, studentId: $studentId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddStudentRouteArgs) return false;
    return key == other.key && studentId == other.studentId;
  }

  @override
  int get hashCode => key.hashCode ^ studentId.hashCode;
}

/// generated route for
/// [AddTeacherScreen]
class AddTeacherRoute extends PageRouteInfo<void> {
  const AddTeacherRoute({List<PageRouteInfo>? children})
      : super(AddTeacherRoute.name, initialChildren: children);

  static const String name = 'AddTeacherRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AddTeacherScreen();
    },
  );
}

/// generated route for
/// [AdminDashboardScreen]
class AdminDashboardRoute extends PageRouteInfo<void> {
  const AdminDashboardRoute({List<PageRouteInfo>? children})
      : super(AdminDashboardRoute.name, initialChildren: children);

  static const String name = 'AdminDashboardRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AdminDashboardScreen();
    },
  );
}

/// generated route for
/// [AdminLoginScreen]
class AdminLoginRoute extends PageRouteInfo<void> {
  const AdminLoginRoute({List<PageRouteInfo>? children})
      : super(AdminLoginRoute.name, initialChildren: children);

  static const String name = 'AdminLoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AdminLoginScreen();
    },
  );
}

/// generated route for
/// [AdminSettingsScreen]
class AdminSettingsRoute extends PageRouteInfo<void> {
  const AdminSettingsRoute({List<PageRouteInfo>? children})
      : super(AdminSettingsRoute.name, initialChildren: children);

  static const String name = 'AdminSettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AdminSettingsScreen();
    },
  );
}

/// generated route for
/// [ClassListScreen]
class ClassListRoute extends PageRouteInfo<void> {
  const ClassListRoute({List<PageRouteInfo>? children})
      : super(ClassListRoute.name, initialChildren: children);

  static const String name = 'ClassListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ClassListScreen();
    },
  );
}

/// generated route for
/// [DashboardScreen]
class DashboardRoute extends PageRouteInfo<DashboardRouteArgs> {
  DashboardRoute({
    Key? key,
    int initialIndex = 0,
    List<PageRouteInfo>? children,
  }) : super(
          DashboardRoute.name,
          args: DashboardRouteArgs(key: key, initialIndex: initialIndex),
          initialChildren: children,
        );

  static const String name = 'DashboardRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<DashboardRouteArgs>(
        orElse: () => const DashboardRouteArgs(),
      );
      return DashboardScreen(key: args.key, initialIndex: args.initialIndex);
    },
  );
}

class DashboardRouteArgs {
  const DashboardRouteArgs({this.key, this.initialIndex = 0});

  final Key? key;

  final int initialIndex;

  @override
  String toString() {
    return 'DashboardRouteArgs{key: $key, initialIndex: $initialIndex}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DashboardRouteArgs) return false;
    return key == other.key && initialIndex == other.initialIndex;
  }

  @override
  int get hashCode => key.hashCode ^ initialIndex.hashCode;
}

/// generated route for
/// [EditStudentScreen]
class EditStudentRoute extends PageRouteInfo<EditStudentRouteArgs> {
  EditStudentRoute({
    Key? key,
    required String studentId,
    List<PageRouteInfo>? children,
  }) : super(
          EditStudentRoute.name,
          args: EditStudentRouteArgs(key: key, studentId: studentId),
          rawPathParams: {'studentId': studentId},
          initialChildren: children,
        );

  static const String name = 'EditStudentRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<EditStudentRouteArgs>(
        orElse: () =>
            EditStudentRouteArgs(studentId: pathParams.getString('studentId')),
      );
      return EditStudentScreen(key: args.key, studentId: args.studentId);
    },
  );
}

class EditStudentRouteArgs {
  const EditStudentRouteArgs({this.key, required this.studentId});

  final Key? key;

  final String studentId;

  @override
  String toString() {
    return 'EditStudentRouteArgs{key: $key, studentId: $studentId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EditStudentRouteArgs) return false;
    return key == other.key && studentId == other.studentId;
  }

  @override
  int get hashCode => key.hashCode ^ studentId.hashCode;
}

/// generated route for
/// [HomeScreen]
class HomeRoute extends PageRouteInfo<HomeRouteArgs> {
  HomeRoute({
    Key? key,
    dynamic Function(int)? onNavigateToTab,
    List<PageRouteInfo>? children,
  }) : super(
          HomeRoute.name,
          args: HomeRouteArgs(key: key, onNavigateToTab: onNavigateToTab),
          initialChildren: children,
        );

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<HomeRouteArgs>(
        orElse: () => const HomeRouteArgs(),
      );
      return HomeScreen(key: args.key, );
    },
  );
}

class HomeRouteArgs {
  const HomeRouteArgs({this.key, this.onNavigateToTab});

  final Key? key;

  final dynamic Function(int)? onNavigateToTab;

  @override
  String toString() {
    return 'HomeRouteArgs{key: $key, onNavigateToTab: $onNavigateToTab}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! HomeRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [MaterialListScreen]
class MaterialListRoute extends PageRouteInfo<void> {
  const MaterialListRoute({List<PageRouteInfo>? children})
      : super(MaterialListRoute.name, initialChildren: children);

  static const String name = 'MaterialListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MaterialListScreen();
    },
  );
}

/// generated route for
/// [MaterialViewerScreen]
class MaterialViewerRoute extends PageRouteInfo<MaterialViewerRouteArgs> {
  MaterialViewerRoute({
    Key? key,
    required MaterialModel file,
    List<PageRouteInfo>? children,
  }) : super(
          MaterialViewerRoute.name,
          args: MaterialViewerRouteArgs(key: key, file: file),
          initialChildren: children,
        );

  static const String name = 'MaterialViewerRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<MaterialViewerRouteArgs>();
      return MaterialViewerScreen(key: args.key, file: args.file);
    },
  );
}

class MaterialViewerRouteArgs {
  const MaterialViewerRouteArgs({this.key, required this.file});

  final Key? key;

  final MaterialModel file;

  @override
  String toString() {
    return 'MaterialViewerRouteArgs{key: $key, file: $file}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! MaterialViewerRouteArgs) return false;
    return key == other.key && file == other.file;
  }

  @override
  int get hashCode => key.hashCode ^ file.hashCode;
}

/// generated route for
/// [OnboardingScreen]
class OnboardingRoute extends PageRouteInfo<void> {
  const OnboardingRoute({List<PageRouteInfo>? children})
      : super(OnboardingRoute.name, initialChildren: children);

  static const String name = 'OnboardingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const OnboardingScreen();
    },
  );
}

/// generated route for
/// [PlannerScreen]
class PlannerRoute extends PageRouteInfo<void> {
  const PlannerRoute({List<PageRouteInfo>? children})
      : super(PlannerRoute.name, initialChildren: children);

  static const String name = 'PlannerRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PlannerScreen();
    },
  );
}

/// generated route for
/// [ProfileScreen]
class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
      : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProfileScreen();
    },
  );
}

/// generated route for
/// [QuizListTeacherScreen]
class QuizListTeacherRoute extends PageRouteInfo<void> {
  const QuizListTeacherRoute({List<PageRouteInfo>? children})
      : super(QuizListTeacherRoute.name, initialChildren: children);

  static const String name = 'QuizListTeacherRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const QuizListTeacherScreen();
    },
  );
}

/// generated route for
/// [QuizQuestionScreen]
class QuizQuestionRoute extends PageRouteInfo<QuizQuestionRouteArgs> {
  QuizQuestionRoute({
    Key? key,
    required String quizId,
    List<PageRouteInfo>? children,
  }) : super(
          QuizQuestionRoute.name,
          args: QuizQuestionRouteArgs(key: key, quizId: quizId),
          rawPathParams: {'quizId': quizId},
          initialChildren: children,
        );

  static const String name = 'QuizQuestionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<QuizQuestionRouteArgs>(
        orElse: () =>
            QuizQuestionRouteArgs(quizId: pathParams.getString('quizId')),
      );
      return QuizQuestionScreen(key: args.key, quizId: args.quizId);
    },
  );
}

class QuizQuestionRouteArgs {
  const QuizQuestionRouteArgs({this.key, required this.quizId});

  final Key? key;

  final String quizId;

  @override
  String toString() {
    return 'QuizQuestionRouteArgs{key: $key, quizId: $quizId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! QuizQuestionRouteArgs) return false;
    return key == other.key && quizId == other.quizId;
  }

  @override
  int get hashCode => key.hashCode ^ quizId.hashCode;
}

/// generated route for
/// [QuizResultScreen]
class QuizResultRoute extends PageRouteInfo<QuizResultRouteArgs> {
  QuizResultRoute({
    Key? key,
    required String quizId,
    required int score,
    required int total,
    List<PageRouteInfo>? children,
  }) : super(
          QuizResultRoute.name,
          args: QuizResultRouteArgs(
            key: key,
            quizId: quizId,
            score: score,
            total: total,
          ),
          rawPathParams: {'quizId': quizId},
          initialChildren: children,
        );

  static const String name = 'QuizResultRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<QuizResultRouteArgs>();
      return QuizResultScreen(
        key: args.key,
        quizId: args.quizId,
        score: args.score,
        total: args.total,
      );
    },
  );
}

class QuizResultRouteArgs {
  const QuizResultRouteArgs({
    this.key,
    required this.quizId,
    required this.score,
    required this.total,
  });

  final Key? key;

  final String quizId;

  final int score;

  final int total;

  @override
  String toString() {
    return 'QuizResultRouteArgs{key: $key, quizId: $quizId, score: $score, total: $total}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! QuizResultRouteArgs) return false;
    return key == other.key &&
        quizId == other.quizId &&
        score == other.score &&
        total == other.total;
  }

  @override
  int get hashCode =>
      key.hashCode ^ quizId.hashCode ^ score.hashCode ^ total.hashCode;
}

/// generated route for
/// [ResetPasswordScreen]
class ResetPasswordRoute extends PageRouteInfo<void> {
  const ResetPasswordRoute({List<PageRouteInfo>? children})
      : super(ResetPasswordRoute.name, initialChildren: children);

  static const String name = 'ResetPasswordRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ResetPasswordScreen();
    },
  );
}

/// generated route for
/// [RoleSelectionScreen]
class RoleSelectionRoute extends PageRouteInfo<void> {
  const RoleSelectionRoute({List<PageRouteInfo>? children})
      : super(RoleSelectionRoute.name, initialChildren: children);

  static const String name = 'RoleSelectionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RoleSelectionScreen();
    },
  );
}

/// generated route for
/// [SemesterListScreen]
class SemesterListRoute extends PageRouteInfo<void> {
  const SemesterListRoute({List<PageRouteInfo>? children})
      : super(SemesterListRoute.name, initialChildren: children);

  static const String name = 'SemesterListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SemesterListScreen();
    },
  );
}

/// generated route for
/// [SplashScreen]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
      : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SplashScreen();
    },
  );
}

/// generated route for
/// [StudentClassDetailScreen]
class StudentClassDetailRoute
    extends PageRouteInfo<StudentClassDetailRouteArgs> {
  StudentClassDetailRoute({
    Key? key,
    required String classId,
    List<PageRouteInfo>? children,
  }) : super(
          StudentClassDetailRoute.name,
          args: StudentClassDetailRouteArgs(key: key, classId: classId),
          rawPathParams: {'classId': classId},
          initialChildren: children,
        );

  static const String name = 'StudentClassDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<StudentClassDetailRouteArgs>(
        orElse: () => StudentClassDetailRouteArgs(
          classId: pathParams.getString('classId'),
        ),
      );
      return StudentClassDetailScreen(key: args.key, classId: args.classId);
    },
  );
}

class StudentClassDetailRouteArgs {
  const StudentClassDetailRouteArgs({this.key, required this.classId});

  final Key? key;

  final String classId;

  @override
  String toString() {
    return 'StudentClassDetailRouteArgs{key: $key, classId: $classId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StudentClassDetailRouteArgs) return false;
    return key == other.key && classId == other.classId;
  }

  @override
  int get hashCode => key.hashCode ^ classId.hashCode;
}

/// generated route for
/// [StudentClassListScreen]
class StudentClassListRoute extends PageRouteInfo<void> {
  const StudentClassListRoute({List<PageRouteInfo>? children})
      : super(StudentClassListRoute.name, initialChildren: children);

  static const String name = 'StudentClassListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StudentClassListScreen();
    },
  );
}

/// generated route for
/// [StudentDetailScreen]
class StudentDetailRoute extends PageRouteInfo<StudentDetailRouteArgs> {
  StudentDetailRoute({
    Key? key,
    required String studentId,
    List<PageRouteInfo>? children,
  }) : super(
          StudentDetailRoute.name,
          args: StudentDetailRouteArgs(key: key, studentId: studentId),
          rawPathParams: {'studentId': studentId},
          initialChildren: children,
        );

  static const String name = 'StudentDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<StudentDetailRouteArgs>(
        orElse: () => StudentDetailRouteArgs(
          studentId: pathParams.getString('studentId'),
        ),
      );
      return StudentDetailScreen(key: args.key, studentId: args.studentId);
    },
  );
}

class StudentDetailRouteArgs {
  const StudentDetailRouteArgs({this.key, required this.studentId});

  final Key? key;

  final String studentId;

  @override
  String toString() {
    return 'StudentDetailRouteArgs{key: $key, studentId: $studentId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StudentDetailRouteArgs) return false;
    return key == other.key && studentId == other.studentId;
  }

  @override
  int get hashCode => key.hashCode ^ studentId.hashCode;
}

/// generated route for
/// [StudentListScreen]
class StudentListRoute extends PageRouteInfo<void> {
  const StudentListRoute({List<PageRouteInfo>? children})
      : super(StudentListRoute.name, initialChildren: children);

  static const String name = 'StudentListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StudentListScreen();
    },
  );
}

/// generated route for
/// [StudentListTeacherScreen]
class StudentListTeacherRoute extends PageRouteInfo<void> {
  const StudentListTeacherRoute({List<PageRouteInfo>? children})
      : super(StudentListTeacherRoute.name, initialChildren: children);

  static const String name = 'StudentListTeacherRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StudentListTeacherScreen();
    },
  );
}

/// generated route for
/// [StudentLoginScreen]
class StudentLoginRoute extends PageRouteInfo<void> {
  const StudentLoginRoute({List<PageRouteInfo>? children})
      : super(StudentLoginRoute.name, initialChildren: children);

  static const String name = 'StudentLoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StudentLoginScreen();
    },
  );
}

/// generated route for
/// [StudentMaterialListScreen]
class StudentMaterialListRoute extends PageRouteInfo<void> {
  const StudentMaterialListRoute({List<PageRouteInfo>? children})
      : super(StudentMaterialListRoute.name, initialChildren: children);

  static const String name = 'StudentMaterialListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StudentMaterialListScreen();
    },
  );
}

/// generated route for
/// [StudentPerformanceScreen]
class StudentPerformanceRoute
    extends PageRouteInfo<StudentPerformanceRouteArgs> {
  StudentPerformanceRoute({
    Key? key,
    String? classId,
    String? studentId,
    String? quizId,
    List<PageRouteInfo>? children,
  }) : super(
          StudentPerformanceRoute.name,
          args: StudentPerformanceRouteArgs(
            key: key,
            classId: classId,
            studentId: studentId,
            quizId: quizId,
          ),
          initialChildren: children,
        );

  static const String name = 'StudentPerformanceRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<StudentPerformanceRouteArgs>(
        orElse: () => const StudentPerformanceRouteArgs(),
      );
      return StudentPerformanceScreen(
        key: args.key,
        classId: args.classId,
        studentId: args.studentId,
        quizId: args.quizId,
      );
    },
  );
}

class StudentPerformanceRouteArgs {
  const StudentPerformanceRouteArgs({
    this.key,
    this.classId,
    this.studentId,
    this.quizId,
  });

  final Key? key;

  final String? classId;

  final String? studentId;

  final String? quizId;

  @override
  String toString() {
    return 'StudentPerformanceRouteArgs{key: $key, classId: $classId, studentId: $studentId, quizId: $quizId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StudentPerformanceRouteArgs) return false;
    return key == other.key &&
        classId == other.classId &&
        studentId == other.studentId &&
        quizId == other.quizId;
  }

  @override
  int get hashCode =>
      key.hashCode ^ classId.hashCode ^ studentId.hashCode ^ quizId.hashCode;
}

/// generated route for
/// [StudentQuizListScreen]
class StudentQuizListRoute extends PageRouteInfo<void> {
  const StudentQuizListRoute({List<PageRouteInfo>? children})
      : super(StudentQuizListRoute.name, initialChildren: children);

  static const String name = 'StudentQuizListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StudentQuizListScreen();
    },
  );
}

/// generated route for
/// [StudentSignupScreen]
class StudentSignupRoute extends PageRouteInfo<void> {
  const StudentSignupRoute({List<PageRouteInfo>? children})
      : super(StudentSignupRoute.name, initialChildren: children);

  static const String name = 'StudentSignupRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StudentSignupScreen();
    },
  );
}

/// generated route for
/// [TeacherClassDetailScreen]
class TeacherClassDetailRoute
    extends PageRouteInfo<TeacherClassDetailRouteArgs> {
  TeacherClassDetailRoute({
    Key? key,
    required String classId,
    List<PageRouteInfo>? children,
  }) : super(
          TeacherClassDetailRoute.name,
          args: TeacherClassDetailRouteArgs(key: key, classId: classId),
          rawPathParams: {'classId': classId},
          initialChildren: children,
        );

  static const String name = 'TeacherClassDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<TeacherClassDetailRouteArgs>(
        orElse: () => TeacherClassDetailRouteArgs(
          classId: pathParams.getString('classId'),
        ),
      );
      return TeacherClassDetailScreen(key: args.key, classId: args.classId);
    },
  );
}

class TeacherClassDetailRouteArgs {
  const TeacherClassDetailRouteArgs({this.key, required this.classId});

  final Key? key;

  final String classId;

  @override
  String toString() {
    return 'TeacherClassDetailRouteArgs{key: $key, classId: $classId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TeacherClassDetailRouteArgs) return false;
    return key == other.key && classId == other.classId;
  }

  @override
  int get hashCode => key.hashCode ^ classId.hashCode;
}

/// generated route for
/// [TeacherClassListScreen]
class TeacherClassListRoute extends PageRouteInfo<void> {
  const TeacherClassListRoute({List<PageRouteInfo>? children})
      : super(TeacherClassListRoute.name, initialChildren: children);

  static const String name = 'TeacherClassListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TeacherClassListScreen();
    },
  );
}

/// generated route for
/// [TeacherDashboardScreen]
class TeacherDashboardRoute extends PageRouteInfo<void> {
  const TeacherDashboardRoute({List<PageRouteInfo>? children})
      : super(TeacherDashboardRoute.name, initialChildren: children);

  static const String name = 'TeacherDashboardRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TeacherDashboardScreen();
    },
  );
}

/// generated route for
/// [TeacherListScreen]
class TeacherListRoute extends PageRouteInfo<void> {
  const TeacherListRoute({List<PageRouteInfo>? children})
      : super(TeacherListRoute.name, initialChildren: children);

  static const String name = 'TeacherListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TeacherListScreen();
    },
  );
}

/// generated route for
/// [TeacherLoginScreen]
class TeacherLoginRoute extends PageRouteInfo<void> {
  const TeacherLoginRoute({List<PageRouteInfo>? children})
      : super(TeacherLoginRoute.name, initialChildren: children);

  static const String name = 'TeacherLoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TeacherLoginScreen();
    },
  );
}

/// generated route for
/// [TeacherNotificationsScreen]
class TeacherNotificationsRoute extends PageRouteInfo<void> {
  const TeacherNotificationsRoute({List<PageRouteInfo>? children})
      : super(TeacherNotificationsRoute.name, initialChildren: children);

  static const String name = 'TeacherNotificationsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TeacherNotificationsScreen();
    },
  );
}

/// generated route for
/// [TeacherQuizDetailScreen]
class TeacherQuizDetailRoute extends PageRouteInfo<TeacherQuizDetailRouteArgs> {
  TeacherQuizDetailRoute({
    Key? key,
    required String quizId,
    List<PageRouteInfo>? children,
  }) : super(
          TeacherQuizDetailRoute.name,
          args: TeacherQuizDetailRouteArgs(key: key, quizId: quizId),
          rawPathParams: {'quizId': quizId},
          initialChildren: children,
        );

  static const String name = 'TeacherQuizDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<TeacherQuizDetailRouteArgs>(
        orElse: () =>
            TeacherQuizDetailRouteArgs(quizId: pathParams.getString('quizId')),
      );
      return TeacherQuizDetailScreen(key: args.key, quizId: args.quizId);
    },
  );
}

class TeacherQuizDetailRouteArgs {
  const TeacherQuizDetailRouteArgs({this.key, required this.quizId});

  final Key? key;

  final String quizId;

  @override
  String toString() {
    return 'TeacherQuizDetailRouteArgs{key: $key, quizId: $quizId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TeacherQuizDetailRouteArgs) return false;
    return key == other.key && quizId == other.quizId;
  }

  @override
  int get hashCode => key.hashCode ^ quizId.hashCode;
}

/// generated route for
/// [TeacherSettingsScreen]
class TeacherSettingsRoute extends PageRouteInfo<void> {
  const TeacherSettingsRoute({List<PageRouteInfo>? children})
      : super(TeacherSettingsRoute.name, initialChildren: children);

  static const String name = 'TeacherSettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TeacherSettingsScreen();
    },
  );
}

/// generated route for
/// [UploadMaterialScreen]
class UploadMaterialRoute extends PageRouteInfo<void> {
  const UploadMaterialRoute({List<PageRouteInfo>? children})
      : super(UploadMaterialRoute.name, initialChildren: children);

  static const String name = 'UploadMaterialRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const UploadMaterialScreen();
    },
  );
}

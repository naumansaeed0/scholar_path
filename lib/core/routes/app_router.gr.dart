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
class AddClassRoute extends PageRouteInfo<AddClassRouteArgs> {
  AddClassRoute({Key? key, String? classId, List<PageRouteInfo>? children})
      : super(
          AddClassRoute.name,
          args: AddClassRouteArgs(key: key, classId: classId),
          initialChildren: children,
        );

  static const String name = 'AddClassRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddClassRouteArgs>(
        orElse: () => const AddClassRouteArgs(),
      );
      return AddClassScreen(key: args.key, classId: args.classId);
    },
  );
}

class AddClassRouteArgs {
  const AddClassRouteArgs({this.key, this.classId});

  final Key? key;

  final String? classId;

  @override
  String toString() {
    return 'AddClassRouteArgs{key: $key, classId: $classId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddClassRouteArgs) return false;
    return key == other.key && classId == other.classId;
  }

  @override
  int get hashCode => key.hashCode ^ classId.hashCode;
}

/// generated route for
/// [AddMaterialScreen]
class AddMaterialRoute extends PageRouteInfo<AddMaterialRouteArgs> {
  AddMaterialRoute({
    Key? key,
    String? materialId,
    List<PageRouteInfo>? children,
  }) : super(
          AddMaterialRoute.name,
          args: AddMaterialRouteArgs(key: key, materialId: materialId),
          initialChildren: children,
        );

  static const String name = 'AddMaterialRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddMaterialRouteArgs>(
        orElse: () => const AddMaterialRouteArgs(),
      );
      return AddMaterialScreen(key: args.key, materialId: args.materialId);
    },
  );
}

class AddMaterialRouteArgs {
  const AddMaterialRouteArgs({this.key, this.materialId});

  final Key? key;

  final String? materialId;

  @override
  String toString() {
    return 'AddMaterialRouteArgs{key: $key, materialId: $materialId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddMaterialRouteArgs) return false;
    return key == other.key && materialId == other.materialId;
  }

  @override
  int get hashCode => key.hashCode ^ materialId.hashCode;
}

/// generated route for
/// [AddQuizScreen]
class AddQuizRoute extends PageRouteInfo<AddQuizRouteArgs> {
  AddQuizRoute({Key? key, String? quizId, List<PageRouteInfo>? children})
      : super(
          AddQuizRoute.name,
          args: AddQuizRouteArgs(key: key, quizId: quizId),
          initialChildren: children,
        );

  static const String name = 'AddQuizRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddQuizRouteArgs>(
        orElse: () => const AddQuizRouteArgs(),
      );
      return AddQuizScreen(key: args.key, quizId: args.quizId);
    },
  );
}

class AddQuizRouteArgs {
  const AddQuizRouteArgs({this.key, this.quizId});

  final Key? key;

  final String? quizId;

  @override
  String toString() {
    return 'AddQuizRouteArgs{key: $key, quizId: $quizId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddQuizRouteArgs) return false;
    return key == other.key && quizId == other.quizId;
  }

  @override
  int get hashCode => key.hashCode ^ quizId.hashCode;
}

/// generated route for
/// [AddSemesterScreen]
class AddSemesterRoute extends PageRouteInfo<AddSemesterRouteArgs> {
  AddSemesterRoute({
    Key? key,
    String? semesterId,
    List<PageRouteInfo>? children,
  }) : super(
          AddSemesterRoute.name,
          args: AddSemesterRouteArgs(key: key, semesterId: semesterId),
          rawPathParams: {'semesterId': semesterId},
          initialChildren: children,
        );

  static const String name = 'AddSemesterRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AddSemesterRouteArgs>(
        orElse: () => AddSemesterRouteArgs(
          semesterId: pathParams.optString('semesterId'),
        ),
      );
      return AddSemesterScreen(key: args.key, semesterId: args.semesterId);
    },
  );
}

class AddSemesterRouteArgs {
  const AddSemesterRouteArgs({this.key, this.semesterId});

  final Key? key;

  final String? semesterId;

  @override
  String toString() {
    return 'AddSemesterRouteArgs{key: $key, semesterId: $semesterId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddSemesterRouteArgs) return false;
    return key == other.key && semesterId == other.semesterId;
  }

  @override
  int get hashCode => key.hashCode ^ semesterId.hashCode;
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
      return AddStudentScreen(key: args.key, studentId: args.studentId);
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
class AddTeacherRoute extends PageRouteInfo<AddTeacherRouteArgs> {
  AddTeacherRoute({Key? key, String? teacherId, List<PageRouteInfo>? children})
      : super(
          AddTeacherRoute.name,
          args: AddTeacherRouteArgs(key: key, teacherId: teacherId),
          rawPathParams: {'teacherId': teacherId},
          initialChildren: children,
        );

  static const String name = 'AddTeacherRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AddTeacherRouteArgs>(
        orElse: () =>
            AddTeacherRouteArgs(teacherId: pathParams.optString('teacherId')),
      );
      return AddTeacherScreen(key: args.key, teacherId: args.teacherId);
    },
  );
}

class AddTeacherRouteArgs {
  const AddTeacherRouteArgs({this.key, this.teacherId});

  final Key? key;

  final String? teacherId;

  @override
  String toString() {
    return 'AddTeacherRouteArgs{key: $key, teacherId: $teacherId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddTeacherRouteArgs) return false;
    return key == other.key && teacherId == other.teacherId;
  }

  @override
  int get hashCode => key.hashCode ^ teacherId.hashCode;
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
class DashboardRoute extends PageRouteInfo<void> {
  const DashboardRoute({List<PageRouteInfo>? children})
      : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DashboardScreen();
    },
  );
}

/// generated route for
/// [LibraryScreen]
class LibraryRoute extends PageRouteInfo<void> {
  const LibraryRoute({List<PageRouteInfo>? children})
      : super(LibraryRoute.name, initialChildren: children);

  static const String name = 'LibraryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LibraryScreen();
    },
  );
}

/// generated route for
/// [LoginScreen]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
      : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LoginScreen();
    },
  );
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
    required Quiz quiz,
    List<PageRouteInfo>? children,
  }) : super(
          QuizQuestionRoute.name,
          args: QuizQuestionRouteArgs(key: key, quiz: quiz),
          initialChildren: children,
        );

  static const String name = 'QuizQuestionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<QuizQuestionRouteArgs>();
      return QuizQuestionScreen(key: args.key, quiz: args.quiz);
    },
  );
}

class QuizQuestionRouteArgs {
  const QuizQuestionRouteArgs({this.key, required this.quiz});

  final Key? key;

  final Quiz quiz;

  @override
  String toString() {
    return 'QuizQuestionRouteArgs{key: $key, quiz: $quiz}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! QuizQuestionRouteArgs) return false;
    return key == other.key && quiz == other.quiz;
  }

  @override
  int get hashCode => key.hashCode ^ quiz.hashCode;
}

/// generated route for
/// [QuizResultScreen]
class QuizResultRoute extends PageRouteInfo<QuizResultRouteArgs> {
  QuizResultRoute({
    Key? key,
    required int score,
    required int total,
    required Quiz quiz,
    List<PageRouteInfo>? children,
  }) : super(
          QuizResultRoute.name,
          args: QuizResultRouteArgs(
            key: key,
            score: score,
            total: total,
            quiz: quiz,
          ),
          initialChildren: children,
        );

  static const String name = 'QuizResultRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<QuizResultRouteArgs>();
      return QuizResultScreen(
        key: args.key,
        score: args.score,
        total: args.total,
        quiz: args.quiz,
      );
    },
  );
}

class QuizResultRouteArgs {
  const QuizResultRouteArgs({
    this.key,
    required this.score,
    required this.total,
    required this.quiz,
  });

  final Key? key;

  final int score;

  final int total;

  final Quiz quiz;

  @override
  String toString() {
    return 'QuizResultRouteArgs{key: $key, score: $score, total: $total, quiz: $quiz}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! QuizResultRouteArgs) return false;
    return key == other.key &&
        score == other.score &&
        total == other.total &&
        quiz == other.quiz;
  }

  @override
  int get hashCode =>
      key.hashCode ^ score.hashCode ^ total.hashCode ^ quiz.hashCode;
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
/// [SettingsScreen]
class SettingsRoute extends PageRouteInfo<void> {
  const SettingsRoute({List<PageRouteInfo>? children})
      : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SettingsScreen();
    },
  );
}

/// generated route for
/// [SignupScreen]
class SignupRoute extends PageRouteInfo<void> {
  const SignupRoute({List<PageRouteInfo>? children})
      : super(SignupRoute.name, initialChildren: children);

  static const String name = 'SignupRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SignupScreen();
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

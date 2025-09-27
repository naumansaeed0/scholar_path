import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'core/routes/app_router.dart';
import 'flows/student/view_models/dashboard_view_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(ScholarPathApp());
}

class ScholarPathApp extends StatelessWidget {
  // Create an instance of the AppRouter
  final _appRouter = AppRouter();

  ScholarPathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardViewModel(),
      child: MaterialApp.router(
        title: 'Scholar-Path',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        routerConfig: _appRouter.config(),
      ),
    );
  }
}

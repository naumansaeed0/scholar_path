// lib/flows/common/splash_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/widgets/common/app_logo.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Toggle this to switch logic easily
  static const bool forceRoleSelection = true;

  @override
  void initState() {
    super.initState();
    // Run navigation after the first frame so context/router is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigate();
    });
  }

  Future<void> _navigate() async {
    if (!mounted) return;

    // Keep splash visible briefly
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    // If the toggle is set, always send to RoleSelection
    if (forceRoleSelection) {
      try {
        // Try a normal replace first
        context.router.replace(const OnboardingRoute());
      } catch (e, st) {
        // If that fails, attempt replaceAll which clears the stack.
        // Also print so you can see the error in debug console.
        // (Replace prints with your logger if you use one)
        print('Failed to replace route with replace(): $e\n$st');
        try {
          context.router.replaceAll([const RoleSelectionRoute()]);
        } catch (e2, st2) {
          print('Failed to replaceAll routes: $e2\n$st2');
        }
      }
      return;
    }

    // Original logic (runs only when forceRoleSelection == false)
    try {
      final settingsBox = Hive.box('settings');
      final seenOnboarding = settingsBox.get(
        'seen_onboarding',
        defaultValue: false,
      ) as bool;

      if (seenOnboarding) {
        context.router.replace(const RoleSelectionRoute());
      } else {
        context.router.replace(const OnboardingRoute());
      }
    } catch (e, st) {
      // In case Hive or routing throws, log and fallback to role selection
      print('Error during splash navigation: $e\n$st');
      try {
        context.router.replaceAll([const RoleSelectionRoute()]);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppLogo(size: 120),
            const SizedBox(height: AppConstants.itemSpacing * 2),
            Text(
              AppConstants.defaultAppTitle,
              style: textTheme.headlineMedium?.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.largeSpacing),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
              strokeWidth: 3.0,
            ),
          ],
        ),
      ),
    );
  }
}




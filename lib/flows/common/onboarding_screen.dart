// lib/flows/common/onboarding_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  final List<_OnboardPageData> _pages = [
    const _OnboardPageData(
      title: 'Welcome to Scholar Path',
      subtitle: 'Your companion for learning and teaching, designed for success.',
      imagePath: 'assets/onboarding_welcome.png',
    ),
    const _OnboardPageData(
      title: 'Upload & Access Materials',
      subtitle: 'Effortlessly share and learn with beautifully organized resources.',
      imagePath: 'assets/onboarding_materials.png',
    ),
    const _OnboardPageData(
      title: 'Quizzes & Smart Analytics',
      subtitle: 'Engaging assessments with insight-rich dashboards to track your growth.',
      imagePath: 'assets/onboarding_analytics.png',
    ),
  ];

  Future<void> _finishOnboarding() async {
    final settingsBox = Hive.box('settings');
    await settingsBox.put('seen_onboarding', true);
    if (!mounted) return;
    context.router.replace(const RoleSelectionRoute());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
        systemOverlayStyle: theme.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (_, index) => _OnboardPage(data: _pages[index]),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.screenPadding,
                vertical: AppConstants.itemSpacing,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Skip Button
                  TextButton(
                    onPressed: _finishOnboarding,
                    style: theme.textButtonTheme.style?.copyWith(
                      foregroundColor: MaterialStateProperty.all(
                          theme.colorScheme.onSurface.withOpacity(0.6)),
                    ),
                    child: const Text('Skip'),
                  ),

                  // Dot Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                          (index) => _buildDot(context, index == _currentIndex),
                    ),
                  ),

                  // --- THIS IS THE FIX ---
                  ElevatedButton(
                    onPressed: () {
                      if (_currentIndex < _pages.length - 1) {
                        _controller.nextPage(
                          duration: AppConstants.defaultAnimationDuration,
                          curve: Curves.easeOutCubic,
                        );
                      } else {
                        _finishOnboarding();
                      }
                    },
                    // Override the style from the theme to give a specific size
                    style: theme.elevatedButtonTheme.style?.copyWith(
                      minimumSize: MaterialStateProperty.all(
                        const Size(110, AppConstants.buttonHeight), // Give a fixed width
                      ),
                    ),
                    child: Text(
                      _currentIndex < _pages.length - 1 ? 'Next' : 'Get Started',
                      style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.elevatedButtonTheme.style?.foregroundColor
                              ?.resolve({}) ??
                              Colors.white),
                    ),
                  ),
                  // --------------------------
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(BuildContext context, bool isActive) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: AppConstants.defaultAnimationDuration,
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      height: 8.0,
      width: isActive ? 24.0 : 8.0,
      decoration: BoxDecoration(
        color: isActive
            ? theme.colorScheme.primary
            : theme.colorScheme.primary.withOpacity(0.3),
        borderRadius: BorderRadius.circular(AppConstants.radius),
      ),
    );
  }
}

// --- Helper Widgets (_OnboardPageData, _OnboardPage) ---

class _OnboardPageData {
  final String title;
  final String subtitle;
  final String imagePath;
  const _OnboardPageData({
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });
}

class _OnboardPage extends StatelessWidget {
  final _OnboardPageData data;
  const _OnboardPage({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.screenPadding * 1.5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: Padding(
              padding:
              const EdgeInsets.only(bottom: AppConstants.largeSpacing),
              child: Image.asset(
                data.imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                const Center(child: Icon(Icons.image_not_supported, size: 100)),
              ),
            ),
          ),
          Text(
            data.title,
            style: textTheme.headlineMedium
                ?.copyWith(color: colorScheme.onSurface),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.itemSpacing),
          Text(
            data.subtitle,
            style: textTheme.bodyLarge
                ?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.largeSpacing * 2),
        ],
      ),
    );
  }
}
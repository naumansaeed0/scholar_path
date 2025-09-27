import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart'; // Make sure this path is correct

@RoutePage()
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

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

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    if (!mounted) return;
    context.router.replace(const RoleSelectionRoute());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Use background color
      appBar: AppBar(
        // No title here, making it full-screen for onboarding impact
        backgroundColor: Colors.transparent, // Transparent app bar
        elevation: 0, // No shadow
        toolbarHeight: 0, // Effectively hide the app bar visually
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => _OnboardPage(data: _pages[i]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.screenPadding,
              vertical: AppConstants.mediumSpacing,
            ),
            child: Row(
              children: [
                // Skip button - less prominent
                TextButton(
                  onPressed: _finish,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary, // Lighter color for skip
                    textStyle: AppFonts.bodyLarge.copyWith(fontWeight: FontWeight.w500),
                  ),
                  child: const Text('Skip'),
                ),
                const Spacer(),
                // Dot Indicator
                Row(
                  children: List.generate(
                    _pages.length,
                        (i) => AnimatedContainer(
                      duration: AppConstants.defaultAnimationDuration,
                      width: i == _index ? 24 : 8, // Wider for current page
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppConstants.radiusSmall), // Rounded corners
                        color: i == _index ? AppColors.primary : AppColors.primaryLight.withOpacity(0.4),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                // Next/Finish button
                ElevatedButton(
                  onPressed: () {
                    if (_index < _pages.length - 1) {
                      _controller.nextPage(
                          duration: AppConstants.defaultAnimationDuration,
                          curve: Curves.easeOut);
                    } else {
                      _finish();
                    }
                  },
                  // Use the ElevatedButton theme defined in app_theme.dart
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(120, AppConstants.buttonHeight),
                  ),
                  child: Text(_index < _pages.length - 1 ? 'Next' : 'Get Started'),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// Data model for each onboarding page
class _OnboardPageData {
  final String title;
  final String subtitle;
  final String imagePath; // Path to the image asset

  const _OnboardPageData({
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });
}

// Widget to display each onboarding page content
class _OnboardPage extends StatelessWidget {
  final _OnboardPageData data;
  const _OnboardPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.screenPaddingLarge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image/Illustration
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.screenPadding),
              child: Image.asset(
                data.imagePath,
                fit: BoxFit.contain,
                // You might want to constrain image size or aspect ratio
                // height: MediaQuery.of(context).size.height * 0.4,
              ),
            ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          // Title
          Text(
            data.title,
            style: AppFonts.headlineLarge.copyWith(color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.smallSpacing),
          // Subtitle
          Text(
            data.subtitle,
            style: AppFonts.bodyLarge.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const Spacer(flex: 1), // Pushes content towards center-top
        ],
      ),
    );
  }
}

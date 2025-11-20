// lib/flows/student/quizzes/quiz_result_screen.dart

import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/quiz_service.dart';

@RoutePage()
class QuizResultScreen extends StatefulWidget {
  final String quizId;
  final int score;
  final int total;

  const QuizResultScreen({
    super.key,
    @PathParam('quizId') required this.quizId,
    required this.score,
    required this.total,
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _animation;
  QuizModel? _quiz;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuiz(); // Load quiz data
    _setupAnimation(); // Set up animation
  }

  void _setupAnimation() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200), // Slightly longer animation
    );

    // Handle division by zero if total is 0
    final double scorePercentage = (widget.total > 0) ? (widget.score / widget.total) : 0.0;

    _animation = Tween<double>(begin: 0.0, end: scorePercentage).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic), // Smoother curve
    );

    _controller.forward();
  }

  /// Loads quiz data from the cache-first repository (synchronous).
  void _loadQuiz() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final quizService = context.read<QuizService>();
      try {
        final quiz = quizService.getQuiz(widget.quizId);
        setState(() {
          _quiz = quiz;
          _loading = false;
        });
      } catch (e) {
        debugPrint("Error loading quiz: $e");
        setState(() => _loading = false);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Loading Results...")),
        body: const LoadingIndicator(),
      );
    }

    // Handle division by zero
    final double scorePercentage = (widget.total > 0) ? (widget.score / widget.total) : 0.0;
    final percentage = (scorePercentage * 100).toStringAsFixed(0);

    String message;
    Color scoreColor;
    IconData feedbackIcon;

    if (scorePercentage >= 0.8) {
      message = "Excellent! 🎉 Keep it up.";
      scoreColor = AppColors.success; // Use theme-defined success color
      feedbackIcon = Icons.star_border_rounded;
    } else if (scorePercentage >= 0.6) {
      message = "Good effort. Review and try again.";
      scoreColor = AppColors.warning; // Use theme-defined warning color
      feedbackIcon = Icons.thumb_up_alt_outlined;
    } else {
      message = "Don't worry! Revise and retry.";
      scoreColor = colorScheme.error; // Use theme error color
      feedbackIcon = Icons.lightbulb_outline_rounded;
    }

    return WillPopScope( // Prevent accidental back navigation
      onWillPop: () async {
        // Instead of false, navigate to dashboard
        context.router.replaceAll([DashboardRoute()]);
        return false; // Prevent default pop
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // No back button
          title: Text(_quiz?.title ?? "Quiz Result"),
          centerTitle: true,
          actions: [ // Add a close button to go to dashboard
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Go to Dashboard',
              onPressed: () => context.router.replaceAll([DashboardRoute()]),
            )
          ],
        ),
        body: Center(
          child: SingleChildScrollView( // Allow scrolling on small screens
            padding: const EdgeInsets.all(AppConstants.screenPadding * 1.5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Score display
                Text(
                  'Your Score',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.largeSpacing),

                // Circular progress indicator
                SizedBox(
                  height: 200,
                  width: 200,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 200,
                            width: 200,
                            child: CircularProgressIndicator(
                              value: _animation.value,
                              strokeWidth: 14, // Thicker
                              backgroundColor: colorScheme.surfaceVariant, // Use theme color
                              valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$percentage%',
                                style: textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: scoreColor,
                                ),
                              ),
                              Text(
                                '${widget.score} / ${widget.total}',
                                style: textTheme.headlineSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppConstants.largeSpacing * 1.5),

                // Feedback message
                Column(
                  children: [
                    Icon(feedbackIcon, size: 48, color: scoreColor),
                    const SizedBox(height: AppConstants.itemSpacing),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        color: scoreColor, // Use text color based on score
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.largeSpacing * 2),

                // --- Replaced with CustomButton ---
                CustomButton(
                  text: 'Retry Quiz',
                  leadingIcon: Icons.refresh,
                  onPressed: () {
                    // Use replace to restart the quiz
                    context.router.replace(QuizQuestionRoute(quizId: widget.quizId));
                  },
                ),
                const SizedBox(height: AppConstants.mediumSpacing),
                CustomButton(
                  text: 'Back to Quiz List',
                  leadingIcon: Icons.list_alt_outlined,
                  isSecondary: true, // Use outlined style
                  onPressed: () {
                    // Navigate to the dashboard quiz tab (index 2)
                    context.router.replaceAll([DashboardRoute(initialIndex: 2)]);
                  },
                ),
                const SizedBox(height: AppConstants.mediumSpacing),
                CustomButton(
                  text: 'Go to Dashboard',
                  leadingIcon: Icons.home_outlined,
                  isSecondary: true,
                  onPressed: () {
                    context.router.replaceAll([DashboardRoute()]); // Go to home tab
                  },
                ),
                // ------------------------------------
              ],
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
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
  final QuizService _quizService = QuizService();
  
  late AnimationController _controller;
  late Animation<double> _animation;
  QuizModel? _quiz;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
    _setupAnimation();
  }

  void _setupAnimation() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    final double scorePercentage = widget.score / widget.total;
    _animation = Tween<double>(begin: 0.0, end: scorePercentage).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  Future<void> _loadQuiz() async {
    try {
      final quiz = await _quizService.getQuiz(widget.quizId);
      setState(() {
        _quiz = quiz;
        _loading = false;
      });
    } catch (e) {
      debugPrint("Error loading quiz: $e");
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Loading Results..."),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final double scorePercentage = widget.score / widget.total;
    final percentage = (scorePercentage * 100).toStringAsFixed(0);

    String message;
    Color scoreColor;
    IconData feedbackIcon;

    if (scorePercentage >= 0.8) {
      message = "Excellent! 🎉 Keep up the great work.";
      scoreColor = Colors.green;
      feedbackIcon = Icons.star;
    } else if (scorePercentage >= 0.6) {
      message = "Good effort 👍 Review weak spots and try again.";
      scoreColor = Colors.orange;
      feedbackIcon = Icons.thumb_up;
    } else {
      message = "Don't worry! 💡 Revise the material and retry.";
      scoreColor = Colors.red;
      feedbackIcon = Icons.lightbulb_outline;
    }

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            _quiz?.title ?? "Quiz Result",
            style: AppFonts.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Score display
                Text(
                  'Your Score',
                  style: AppFonts.headlineSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.screenPaddingLarge),
                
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
                              strokeWidth: 12,
                              backgroundColor: scoreColor.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$percentage%',
                                style: AppFonts.displayMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: scoreColor,
                                ),
                              ),
                              Text(
                                '${widget.score} / ${widget.total}',
                                style: AppFonts.headlineSmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppConstants.screenPaddingLarge),
                
                // Feedback message
                Column(
                  children: [
                    Icon(
                      feedbackIcon,
                      size: 48,
                      color: scoreColor,
                    ),
                    const SizedBox(height: AppConstants.smallSpacing),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppFonts.titleLarge.copyWith(
                        color: scoreColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.screenPaddingLarge),
                
                // Action buttons
                ElevatedButton.icon(
                  onPressed: () {
                    context.router.push(
                      QuizQuestionRoute(quizId: widget.quizId),
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text("Retry Quiz"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                    ),
                    textStyle: AppFonts.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.mediumSpacing),
                OutlinedButton.icon(
                  onPressed: () {
                    context.router.replaceAll([const StudentQuizListRoute()]);
                  },
                  icon: const Icon(Icons.list),
                  label: const Text("Back to Quiz List"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                    ),
                    textStyle: AppFonts.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.mediumSpacing),
                OutlinedButton.icon(
                  onPressed: () {
                    context.router.replaceAll([const DashboardRoute()]);
                  },
                  icon: const Icon(Icons.home),
                  label: const Text("Go to Dashboard"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: BorderSide(color: AppColors.textSecondary.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                    ),
                    textStyle: AppFonts.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

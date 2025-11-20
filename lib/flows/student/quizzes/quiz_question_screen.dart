// lib/flows/student/quizzes/quiz_question_screen.dart

import 'package:scholar_path/core/app_theme.dart';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/student/widgets/quiz_option_tile.dart'; // Import refactored widget
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/quiz_service.dart';

@RoutePage()
class QuizQuestionScreen extends StatefulWidget {
  final String quizId;
  const QuizQuestionScreen({super.key, @PathParam('quizId') required this.quizId});

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  // Services will be accessed via context.read

  QuizModel? _quiz;
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOptionIndex;
  List<int> _answers = []; // Stores the selected index for each question
  bool _loading = true;
  bool _quizCompleted = false;
  bool _answerRevealed = false; // State to show correct/incorrect

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  /// Loads quiz data from the cache-first repository (synchronous).
  void _loadQuiz() {
    // Use context.read safely in initState OR move to didChangeDependencies
    // For simplicity, let's assume it's safe or use post-frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final quizService = context.read<QuizService>();
      try {
        final quiz = quizService.getQuiz(widget.quizId);
        if (quiz != null) {
          setState(() {
            _quiz = quiz;
            _answers = List.filled(quiz.questions.length, -1);
            _loading = false;
          });
        } else {
          setState(() => _loading = false); // Quiz not found
        }
      } catch (e) {
        debugPrint("Error loading quiz: $e");
        setState(() => _loading = false);
      }
    });
  }

  void _onOptionSelected(int index) {
    if (_answerRevealed || _quizCompleted) return; // Don't allow changes after selection

    final question = _quiz!.questions[_currentIndex];
    setState(() {
      _selectedOptionIndex = index;
      _answers[_currentIndex] = index;
      _answerRevealed = true; // Show correct/incorrect feedback

      if (index == question.correctAnswerIndex) {
        _score++;
      }
    });

    // Wait 2 seconds before moving to the next question or completing
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (_currentIndex < _quiz!.questions.length - 1) {
        // Move to next question
        setState(() {
          _currentIndex++;
          _selectedOptionIndex = null; // Reset selection
          _answerRevealed = false; // Hide feedback
        });
      } else {
        // End of quiz
        _completeQuiz();
      }
    });
  }

  Future<void> _completeQuiz() async {
    if (_quizCompleted) return; // Prevent double submission
    setState(() => _quizCompleted = true);

    // Get services from Provider
    final authService = context.read<AuthService>();
    final quizService = context.read<QuizService>();

    try {
      final user = authService.firebaseUser;
      if (user != null) {
        // Submit quiz results to backend
        await quizService.submitQuiz(
          studentId: user.uid,
          quizId: _quiz!.id,
          answers: _answers,
          score: _score, // Send the raw score
          // total: _quiz!.questions.length, // Service/Repo can add this
        );
      }
    } catch (e) {
      debugPrint("Error submitting quiz: $e");
      // Handle submission error if needed
    }

    if (mounted) {
      // Navigate to results screen
      context.router.replace( // Use replace to prevent going back to questions
        QuizResultRoute(
          quizId: _quiz!.id,
          score: _score,
          total: _quiz!.questions.length,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Loading Quiz...")),
        body: const LoadingIndicator(),
      );
    }

    if (_quiz == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Quiz Not Found")),
        body: const Center(
          child: Text("Quiz not found or has been removed."),
        ),
      );
    }

    // Quiz is loaded, safe to access _quiz!
    final question = _quiz!.questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // Prevent going back mid-quiz
        title: Text(_quiz!.title, style: theme.appBarTheme.titleTextStyle, maxLines: 1, overflow: TextOverflow.ellipsis,),
        centerTitle: true,
        actions: [
          // Question X of Y counter
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: colorScheme.onPrimary.withOpacity(0.2), // Use theme color
              borderRadius: BorderRadius.circular(AppConstants.radius),
            ),
            child: Text(
              '${_currentIndex + 1} / ${_quiz!.questions.length}',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onPrimary, // Use theme color
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding / 2), // Half padding
        child: Card(
          elevation: theme.cardTheme.elevation ?? AppConstants.cardElevation,
          shape: theme.cardTheme.shape ?? RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.mediumSpacing), // Use medium padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress indicator
                ClipRRect( // Clip for rounded corners
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / _quiz!.questions.length,
                    backgroundColor: colorScheme.primary.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                    minHeight: 8, // Make it a bit thicker
                  ),
                ),
                const SizedBox(height: AppConstants.mediumSpacing),

                // Question text
                Text(
                  question.questionText,
                  style: textTheme.titleLarge?.copyWith( // Use theme text style
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface, // Use theme text color
                  ),
                ),
                const SizedBox(height: AppConstants.largeSpacing),

                // Options List
                Expanded(
                  child: ListView.builder(
                    itemCount: question.options.length,
                    itemBuilder: (context, index) {
                      final optionText = question.options[index];
                      final isSelected = _selectedOptionIndex == index;
                      final isCorrect = question.correctAnswerIndex == index;

                      // Use our refactored QuizOptionTile
                      return QuizOptionTile(
                        optionText: optionText,
                        optionLetter: String.fromCharCode(65 + index), // A, B, C...
                        isSelected: isSelected,
                        // Only show correct/incorrect *after* answer is revealed
                        isCorrect: _answerRevealed ? isCorrect : null,
                        onTap: () => _onOptionSelected(index),
                      );
                    },
                  ),
                ),

                // Time limit indicator
                if (_quiz!.timeLimitMinutes > 0) ...[
                  const Divider(height: AppConstants.mediumSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.timer_outlined, // Use outline icon
                        size: 16,
                        color: colorScheme.onSurfaceVariant, // Use secondary text color
                      ),
                      const SizedBox(width: AppConstants.smallSpacing),
                      Text(
                        "Time limit: ${_quiz!.timeLimitMinutes} minutes",
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
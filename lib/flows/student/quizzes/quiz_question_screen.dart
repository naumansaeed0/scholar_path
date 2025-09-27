import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/auth_service.dart';

@RoutePage()
class QuizQuestionScreen extends StatefulWidget {
  final String quizId;
  const QuizQuestionScreen({super.key, @PathParam('quizId') required this.quizId});

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  final QuizService _quizService = QuizService();
  final AuthService _authService = AuthService();
  
  QuizModel? _quiz;
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOptionIndex;
  List<int> _answers = [];
  bool _loading = true;
  bool _quizCompleted = false;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    try {
      final quiz = await _quizService.getQuiz(widget.quizId);
      if (quiz != null) {
        setState(() {
          _quiz = quiz;
          _answers = List.filled(quiz.questions.length, -1);
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading quiz: $e");
      setState(() => _loading = false);
    }
  }

  void _onOptionSelected(int index) {
    if (_selectedOptionIndex != null || _quizCompleted) return;

    setState(() {
      _selectedOptionIndex = index;
      _answers[_currentIndex] = index;
      
      final question = _quiz!.questions[_currentIndex];
      if (index == question.correctAnswerIndex) {
        _score++;
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (_currentIndex < _quiz!.questions.length - 1) {
        setState(() {
          _currentIndex++;
          _selectedOptionIndex = null;
        });
      } else {
        _completeQuiz();
      }
    });
  }

  Future<void> _completeQuiz() async {
    setState(() => _quizCompleted = true);
    
    try {
      final user = _authService.currentUser;
      if (user != null) {
        // TODO: Submit quiz results to backend
        await _quizService.submitQuiz(
          studentId: user.uid,
          quizId: _quiz!.id,
          answers: _answers,
          score: _score,
        );
      }
    } catch (e) {
      debugPrint("Error submitting quiz: $e");
    }

    if (mounted) {
      context.router.push(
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
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Loading Quiz..."),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_quiz == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Quiz Not Found"),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text("Quiz not found or has been removed."),
        ),
      );
    }

    final question = _quiz!.questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(_quiz!.title),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${_currentIndex + 1} / ${_quiz!.questions.length}',
              style: AppFonts.bodyMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Card(
          elevation: AppConstants.cardElevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress indicator
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / _quiz!.questions.length,
                  backgroundColor: AppColors.primary.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
                const SizedBox(height: AppConstants.mediumSpacing),
                
                // Question number
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.smallSpacing,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  ),
                  child: Text(
                    'Question ${_currentIndex + 1} of ${_quiz!.questions.length}',
                    style: AppFonts.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.mediumSpacing),
                
                // Question text
                Text(
                  question.questionText,
                  style: AppFonts.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppConstants.screenPaddingLarge),
                
                // Options
                Expanded(
                  child: ListView.builder(
                    itemCount: question.options.length,
                    itemBuilder: (context, index) {
                      final optionText = question.options[index];
                      final isSelected = _selectedOptionIndex == index;
                      final isCorrect = question.correctAnswerIndex == index;

                      Color? tileColor;
                      IconData? trailingIcon;
                      Color? borderColor;

                      if (_selectedOptionIndex != null) {
                        if (isCorrect) {
                          tileColor = Colors.green.withOpacity(0.1);
                          trailingIcon = Icons.check_circle;
                          borderColor = Colors.green;
                        } else if (isSelected) {
                          tileColor = Colors.red.withOpacity(0.1);
                          trailingIcon = Icons.cancel;
                          borderColor = Colors.red;
                        }
                      }

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(bottom: AppConstants.smallSpacing),
                        decoration: BoxDecoration(
                          color: tileColor,
                          borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                          border: Border.all(
                            color: borderColor ?? Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: ListTile(
                          onTap: () => _onOptionSelected(index),
                          leading: CircleAvatar(
                            backgroundColor: isSelected
                                ? (isCorrect ? Colors.green : Colors.red)
                                : AppColors.primary,
                            child: Text(
                              String.fromCharCode(65 + index), // A, B, C, D
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            optionText,
                            style: AppFonts.bodyLarge.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          trailing: trailingIcon != null
                              ? Icon(
                                  trailingIcon,
                                  color: isCorrect ? Colors.green : Colors.red,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
                
                // Time limit indicator
                if (_quiz!.timeLimitMinutes > 0) ...[
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Row(
                    children: [
                      Icon(
                        Icons.timer,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppConstants.smallSpacing),
                      Text(
                        "Time limit: ${_quiz!.timeLimitMinutes} minutes",
                        style: AppFonts.bodySmall.copyWith(
                          color: AppColors.textSecondary,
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

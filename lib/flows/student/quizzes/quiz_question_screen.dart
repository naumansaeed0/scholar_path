// lib/flows/student/quizzes/quiz_question_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/quiz_result.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/quiz_result_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class QuizQuestionScreen extends StatefulWidget {
  final String quizId;

  const QuizQuestionScreen({
    super.key,
    @PathParam('quizId') required this.quizId,
  });

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  QuizModel? _quiz;
  bool _isLoading = true;
  int _currentQuestionIndex = 0;
  final Map<int, int> _answers = {};
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    try {
      final quiz = await context.read<QuizService>().getQuiz(widget.quizId);
      if (mounted) {
        setState(() {
          _quiz = quiz;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _submitQuiz() async {
    if (_quiz == null) return;
    setState(() => _isSubmitting = true);

    int correctCount = 0;
    final totalQuestions = _quiz!.questions.length;

    for (int i = 0; i < totalQuestions; i++) {
      final question = _quiz!.questions[i];
      final userAnswer = _answers[i];
      if (userAnswer != null && userAnswer == question.correctAnswerIndex) {
        correctCount++;
      }
    }

    final double scorePercentage = (totalQuestions > 0) ? (correctCount / totalQuestions) * 100 : 0.0;
    final user = context.read<AuthService>().firebaseUser;

    if (user != null) {
      final result = QuizResult(
        id: const Uuid().v4(),
        quizId: _quiz!.id,
        studentId: user.uid,
        score: scorePercentage,
        totalQuestions: totalQuestions,
        correctAnswers: correctCount,
        completedAt: DateTime.now(),
      );

      try {
        await context.read<QuizResultService>().addQuizResult(result);
        // FORCE REFRESH
        await context.read<DashboardViewModel>().loadCurrentStudent(user.uid, forceRefresh: true);
      } catch (e) {
        debugPrint("Error saving result: $e");
      }
    }

    if (mounted) {
      context.router.replace(
        QuizResultRoute(
          quizId: widget.quizId,
          score: correctCount,
          total: totalQuestions,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) return const Scaffold(body: LoadingIndicator());
    if (_quiz == null) return const Scaffold(body: Center(child: Text("Quiz not found")));

    final question = _quiz!.questions[_currentQuestionIndex];
    final isLastQuestion = _currentQuestionIndex == _quiz!.questions.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(_quiz!.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / _quiz!.questions.length,
            backgroundColor: theme.colorScheme.surfaceVariant,
            valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Question ${_currentQuestionIndex + 1}/${_quiz!.questions.length}",
              style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.secondary),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              question.questionText,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppConstants.largeSpacing),
            Expanded(
              child: ListView.separated(
                itemCount: question.options.length,
                separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                itemBuilder: (ctx, index) {
                  final isSelected = _answers[_currentQuestionIndex] == index;
                  return InkWell(
                    onTap: () => setState(() => _answers[_currentQuestionIndex] = index),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected ? theme.colorScheme.primaryContainer : theme.cardColor,
                        border: Border.all(
                          color: isSelected ? theme.colorScheme.primary : theme.dividerColor,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: isSelected ? theme.colorScheme.primary : theme.disabledColor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              question.options[index],
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Row(
              children: [
                if (_currentQuestionIndex > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting ? null : () => setState(() => _currentQuestionIndex--),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text("Previous"),
                    ),
                  ),
                if (_currentQuestionIndex > 0) const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: isLastQuestion ? "Submit Quiz" : "Next Question",
                    isLoading: _isSubmitting,
                    onPressed: () {
                      if (isLastQuestion) {
                        _submitQuiz();
                      } else {
                        setState(() => _currentQuestionIndex++);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
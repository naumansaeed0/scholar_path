import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class QuizQuestionScreen extends StatefulWidget {
  final Quiz quiz;
  const QuizQuestionScreen({super.key, required this.quiz});

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  int currentIndex = 0;
  int score = 0;
  int? selectedOptionIndex;

  void onOptionSelected(int index) {
    if (selectedOptionIndex != null) return;

    setState(() {
      selectedOptionIndex = index;
      final question = widget.quiz.questions[currentIndex];
      if (index == question['answerIndex']) score++;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (currentIndex < widget.quiz.questions.length - 1) {
        setState(() {
          currentIndex++;
          selectedOptionIndex = null;
        });
      } else {
        context.router.replace(
          QuizResultRoute(
            score: score,
            total: widget.quiz.questions.length,
            quiz: widget.quiz,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.quiz.questions[currentIndex];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(widget.quiz.title),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Question ${currentIndex + 1} of ${widget.quiz.questions.length}',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  question['question'],
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...question['options'].asMap().entries.map((entry) {
                  final optionIndex = entry.key;
                  final optionText = entry.value;
                  final isSelected = selectedOptionIndex == optionIndex;
                  final isCorrect = question['answerIndex'] == optionIndex;

                  Color? tileColor;
                  IconData? trailingIcon;

                  if (selectedOptionIndex != null) {
                    if (isCorrect) {
                      tileColor = Colors.green.withOpacity(0.1);
                      trailingIcon = Icons.check_circle_rounded;
                    } else if (isSelected) {
                      tileColor = Colors.red.withOpacity(0.1);
                      trailingIcon = Icons.cancel_rounded;
                    }
                  }

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: tileColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? (isCorrect ? Colors.green : Colors.red)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: ListTile(
                      onTap: () => onOptionSelected(optionIndex),
                      leading: CircleAvatar(
                        backgroundColor: isSelected
                            ? (isCorrect ? Colors.green : Colors.red)
                            : Theme.of(context).colorScheme.primary,
                        child: Text(
                          '${optionIndex + 1}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(optionText),
                      trailing: trailingIcon != null
                          ? Icon(trailingIcon,
                          color: isCorrect ? Colors.green : Colors.red)
                          : null,
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

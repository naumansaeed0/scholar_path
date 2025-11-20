// lib/flows/teacher/widgets/quiz_card_teacher.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';

class QuizCardTeacher extends StatelessWidget {
  final QuizModel quiz;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onView;

  const QuizCardTeacher({
    super.key,
    required this.quiz,
    this.onEdit,
    this.onDelete,
    this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final cardTheme = theme.cardTheme;

    return Card(
      elevation: cardTheme.elevation ?? 5,
      margin: const EdgeInsets.only(bottom: AppConstants.mediumSpacing),
      shape: cardTheme.shape ?? RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: colorScheme.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.quiz_outlined, // Use outline icon
                    color: colorScheme.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: AppConstants.mediumSpacing),
                Expanded(
                  child: Text(
                    quiz.title,
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            Text(
              "Questions: ${quiz.questions.length}",
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            // Use a ButtonBar for consistent spacing
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                if (onDelete != null)
                  TextButton.icon( // Use TextButton for destructive action
                    onPressed: onDelete,
                    icon: Icon(Icons.delete_outline, size: 18, color: colorScheme.error),
                    label: Text("Delete", style: textTheme.labelLarge?.copyWith(color: colorScheme.error)),
                  ),
                if (onView != null)
                  CustomButton( // Use CustomButton (secondary)
                    text: "View",
                    onPressed: onView,
                    isSecondary: true,
                    fullWidth: false,
                    leadingIcon: Icons.remove_red_eye_outlined,
                  ),
                if (onEdit != null)
                  CustomButton( // Use CustomButton (primary)
                    text: "Edit",
                    onPressed: onEdit,
                    fullWidth: false,
                    leadingIcon: Icons.edit_outlined,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
// lib/flows/student/widgets/quiz_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/models/quiz_model.dart'; // Import model

class QuizCard extends StatelessWidget {
  final QuizModel quiz;
  final VoidCallback onTap;

  const QuizCard({
    super.key,
    required this.quiz,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final cardTheme = theme.cardTheme;

    return Card(
      elevation: cardTheme.elevation ?? AppConstants.cardElevation,
      margin: const EdgeInsets.symmetric(vertical: AppConstants.smallSpacing / 2), // Consistent spacing
      shape: cardTheme.shape ?? RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
      ),
      color: cardTheme.color ?? colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radius), // Match card shape
        splashColor: colorScheme.primary.withOpacity(0.1), // Use theme splash
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.itemSpacing), // Use item padding
          child: Row(
            children: [
              // Icon Container
              Container(
                padding: const EdgeInsets.all(AppConstants.smallSpacing),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1), // Use theme color
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                ),
                child: Icon(
                  Icons.quiz_outlined, // Use outline icon
                  size: AppConstants.iconSize, // Use theme constant
                  color: colorScheme.primary, // Use theme color
                ),
              ),
              const SizedBox(width: AppConstants.itemSpacing), // Consistent spacing
              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title,
                      style: textTheme.titleMedium?.copyWith( // Use theme text style
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppConstants.smallSpacing / 2),
                    // Combine question count and time limit
                    Text(
                      "${quiz.questions.length} Questions • ${quiz.timeLimitMinutes} min",
                      style: textTheme.bodySmall?.copyWith( // Use smaller text style
                        color: colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Trailing Icon
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colorScheme.onSurfaceVariant.withOpacity(0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
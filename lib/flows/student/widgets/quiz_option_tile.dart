// lib/flows/student/widgets/quiz_option_tile.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class QuizOptionTile extends StatelessWidget {
  final String optionText;
  final bool isSelected;
  final VoidCallback onTap;
  final bool? isCorrect; // Optional: To show correct/incorrect status after selection
  final String optionLetter; // e.g., "A", "B", "C"

  const QuizOptionTile({
    super.key,
    required this.optionText,
    required this.isSelected,
    required this.onTap,
    required this.optionLetter,
    this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final cardTheme = theme.cardTheme;

    // Determine background and border based on state
    Color backgroundColor = cardTheme.color ?? colorScheme.surface;
    Color borderColor = colorScheme.outline.withOpacity(0.3); // Default subtle border
    Color textColor = colorScheme.onSurface;
    Color letterBackgroundColor = colorScheme.primary.withOpacity(0.1);
    Color letterTextColor = colorScheme.primary;
    IconData? trailingIcon;
    Color? trailingIconColor;

    if (isSelected) {
      if (isCorrect == true) { // Correctly selected
        backgroundColor = AppColors.success.withOpacity(0.1); // Use theme success color
        borderColor = AppColors.success;
        textColor = colorScheme.onSurface; // Keep text readable
        letterBackgroundColor = AppColors.success;
        letterTextColor = Colors.white; // Or colorScheme.onSuccess if defined
        trailingIcon = Icons.check_circle_outline;
        trailingIconColor = AppColors.success;
      } else if (isCorrect == false) { // Incorrectly selected
        backgroundColor = colorScheme.error.withOpacity(0.1); // Use theme error color
        borderColor = colorScheme.error;
        textColor = colorScheme.onErrorContainer; // Use appropriate contrast color
        letterBackgroundColor = colorScheme.error;
        letterTextColor = colorScheme.onError;
        trailingIcon = Icons.cancel_outlined;
        trailingIconColor = colorScheme.error;
      } else { // Selected, but not yet revealed
        backgroundColor = colorScheme.primaryContainer.withOpacity(0.3); // Use theme selection color
        borderColor = colorScheme.primary;
        textColor = colorScheme.primary; // Highlight selected text
        letterBackgroundColor = colorScheme.primary;
        letterTextColor = colorScheme.onPrimary;
      }
    } else if (isCorrect == true) { // Correct answer, but not selected by user
      backgroundColor = AppColors.success.withOpacity(0.05);
      borderColor = AppColors.success.withOpacity(0.5);
      // Keep default text color
      trailingIcon = Icons.check_circle_outline;
      trailingIconColor = AppColors.success.withOpacity(0.7);
    }


    return Card(
      elevation: isSelected ? 2 : (cardTheme.elevation ?? AppConstants.cardElevation) / 2 , // Slight elevation change
      margin: const EdgeInsets.symmetric(vertical: AppConstants.smallSpacing / 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        side: BorderSide(color: borderColor, width: isSelected || isCorrect == true ? 1.5 : 1.0), // Border for feedback
      ),
      color: backgroundColor, // Apply dynamic background
      child: InkWell( // Use InkWell for tap feedback
        onTap: (isCorrect == null) ? onTap : null, // Disable tap after result is shown
        borderRadius: BorderRadius.circular(AppConstants.radius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.itemSpacing, vertical: 14), // Adjust padding
          child: Row(
            children: [
              // Letter Circle
              CircleAvatar(
                radius: 14,
                backgroundColor: letterBackgroundColor,
                child: Text(
                  optionLetter,
                  style: textTheme.labelMedium?.copyWith(
                    color: letterTextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.itemSpacing),
              // Option Text
              Expanded(
                child: Text(
                  optionText,
                  style: textTheme.bodyLarge?.copyWith( // Use bodyLarge for options
                    color: textColor,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
              // Trailing Icon (Check/Cross)
              if (trailingIcon != null)
                Padding(
                  padding: const EdgeInsets.only(left: AppConstants.smallSpacing),
                  child: Icon(trailingIcon, color: trailingIconColor, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
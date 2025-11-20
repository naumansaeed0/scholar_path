// lib/flows/student/widgets/progress_indicator_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class ProgressIndicatorCard extends StatelessWidget {
  final String title;
  final double value; // 0.0 to 1.0

  const ProgressIndicatorCard({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final cardTheme = theme.cardTheme;

    // Ensure value is clamped between 0 and 1
    final clampedValue = value.clamp(0.0, 1.0);
    // Determine color based on progress (optional)
    final progressColor = clampedValue > 0.7 ? AppColors.success : (clampedValue > 0.4 ? AppColors.warning : colorScheme.primary);


    return Card(
      // Use theme card properties
      shape: cardTheme.shape ?? RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
      ),
      elevation: cardTheme.elevation ?? AppConstants.cardElevation,
      color: cardTheme.color ?? colorScheme.surface,
      margin: const EdgeInsets.symmetric(vertical: AppConstants.smallSpacing / 2),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing), // Use medium padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith( // Use theme text style
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppConstants.itemSpacing), // Consistent spacing
            // Use ClipRRect for rounded corners on the indicator itself
            ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              child: LinearProgressIndicator(
                value: clampedValue,
                minHeight: 10, // Slightly thicker
                color: progressColor, // Use determined color or theme primary
                backgroundColor: colorScheme.onSurface.withOpacity(0.1), // Use theme background color
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing), // Consistent spacing
            Text(
              // Format percentage nicely
              '${(clampedValue * 100).toStringAsFixed(0)}% complete',
              style: textTheme.bodySmall?.copyWith( // Use theme text style
                color: colorScheme.onSurfaceVariant, // Use secondary text color
              ),
            ),
          ],
        ),
      ),
    );
  }
}
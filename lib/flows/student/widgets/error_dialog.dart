// lib/flows/student/widgets/error_dialog.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

/// Shows a standardized error dialog.
void showErrorDialog(BuildContext context, String message) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final textTheme = theme.textTheme;

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      // Use theme properties for styling
      backgroundColor: theme.dialogBackgroundColor, // Use dialog background
      shape: theme.dialogTheme.shape ?? RoundedRectangleBorder( // Use dialog shape
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge), // Fallback radius
      ),
      // Consistent padding using constants
      titlePadding: const EdgeInsets.fromLTRB(AppConstants.largeSpacing, AppConstants.largeSpacing, AppConstants.largeSpacing, AppConstants.smallSpacing),
      contentPadding: const EdgeInsets.symmetric(horizontal: AppConstants.largeSpacing, vertical: AppConstants.mediumSpacing),
      actionsPadding: const EdgeInsets.all(AppConstants.smallSpacing), // Standard padding for actions

      // Title with Icon
      title: Row(
        children: [
          Icon(Icons.error_outline, color: colorScheme.error), // Use theme error color
          const SizedBox(width: AppConstants.itemSpacing),
          Text(
            'Error',
            style: textTheme.titleLarge?.copyWith( // Use theme text style
              color: colorScheme.error, // Use theme error color
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      // Content message
      content: Text(
        message,
        style: textTheme.bodyLarge?.copyWith( // Use theme text style
          color: colorScheme.onSurface, // Use standard text color
        ),
      ),
      // Action button
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          // Use theme's TextButton style
          style: theme.textButtonTheme.style,
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
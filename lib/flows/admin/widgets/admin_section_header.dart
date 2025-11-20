// lib/flows/admin/widgets/admin_section_header.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class AdminSectionHeader extends StatelessWidget {
  final String title;

  const AdminSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Padding(
      // Use standard padding
      padding: const EdgeInsets.fromLTRB(
        AppConstants.screenPadding, // Horizontal
        AppConstants.mediumSpacing, // Top
        AppConstants.screenPadding, // Horizontal
        AppConstants.smallSpacing,  // Bottom
      ),
      child: Text(
        title,
        style: textTheme.titleLarge?.copyWith( // Use theme style
          color: colorScheme.primary, // Use theme color
          fontWeight: FontWeight.bold, // Make it stand out
        ),
      ),
    );
  }
}
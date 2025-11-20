// lib/flows/admin/widgets/admin_stats_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class AdminStatsCard extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;

  const AdminStatsCard({
    super.key,
    required this.label,
    required this.count,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final cardTheme = theme.cardTheme;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.screenPadding,
        vertical: AppConstants.smallSpacing,
      ),
      elevation: cardTheme.elevation,
      shape: cardTheme.shape,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing), // Use consistent padding
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colorScheme.primary.withOpacity(0.1), // Use theme color
              child: Icon(icon, color: colorScheme.primary), // Use theme color
              radius: 24, // Explicit radius
            ),
            const SizedBox(width: AppConstants.mediumSpacing),
            Expanded(
              child: Text(label, style: textTheme.titleMedium), // Use theme style
            ),
            Text(
              count.toString(),
              style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary), // Use theme style
            ),
          ],
        ),
      ),
    );
  }
}
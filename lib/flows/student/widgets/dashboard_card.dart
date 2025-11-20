// lib/flows/student/widgets/dashboard_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color; // Specific background color override

  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardTheme = theme.cardTheme;
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    // Determine background and foreground colors
    final bgColor = color ?? cardTheme.color ?? colorScheme.surface; // Use override or theme default
    // Check brightness of background to decide foreground color
    final foregroundColor = ThemeData.estimateBrightnessForColor(bgColor) == Brightness.dark
        ? Colors.white // Use white on dark backgrounds
        : colorScheme.primary; // Use primary on light backgrounds

    return Card(
      elevation: cardTheme.elevation ?? AppConstants.cardElevation,
      shape: cardTheme.shape ?? RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge), // Use large radius for dashboard
      ),
      color: bgColor, // Apply determined background color
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge), // Match card shape
        splashColor: foregroundColor.withOpacity(0.1), // Use foreground for splash
        child: Padding(
          // Use consistent padding
          padding: const EdgeInsets.all(AppConstants.mediumSpacing),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40, // Keep size
                color: foregroundColor, // Apply determined foreground color
              ),
              const SizedBox(height: AppConstants.itemSpacing), // Consistent spacing
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith( // Use theme text style
                  fontWeight: FontWeight.w600, // Keep bold override
                  color: foregroundColor, // Apply determined foreground color
                ),
                maxLines: 2, // Prevent overflow
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
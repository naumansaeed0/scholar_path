// lib/widgets/app_action_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class AppActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor; // Optional color override

  const AppActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardTheme = theme.cardTheme;
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      // Use theme properties
      elevation: cardTheme.elevation ?? AppConstants.cardElevation,
      shape: cardTheme.shape ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          ),
      child: InkWell(
        // Ensure InkWell matches card shape
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.cardPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                // Use iconColor override or theme primary color
                color: iconColor ?? colorScheme.primary,
              ),
              const SizedBox(height: AppConstants.itemSpacing / 2),
              Text(
                title,
                textAlign: TextAlign.center,
                // Use theme text style
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold, // Keep bold override
                  color: colorScheme.onSurface,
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
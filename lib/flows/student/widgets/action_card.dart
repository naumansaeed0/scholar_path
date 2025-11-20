// lib/flows/student/widgets/action_card.dart

import 'package:scholar_path/core/app_theme.dart';

import 'package:flutter/material.dart';

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Color>? iconContainerGradient; // Allow gradient override
  final VoidCallback? onTap;

  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconContainerGradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final cardTheme = theme.cardTheme;

    // Default gradient using theme colors if none provided
    final defaultGradient = LinearGradient(
      colors: [colorScheme.primary, colorScheme.primaryContainer],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Card(
      // Use card theme properties
      elevation: cardTheme.elevation ?? AppConstants.cardElevation,
      shape: cardTheme.shape ?? RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius), // Use standard radius
      ),
      margin: const EdgeInsets.symmetric(vertical: AppConstants.smallSpacing / 2), // Consistent spacing
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radius), // Match card shape
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.mediumSpacing), // Use medium padding
          child: Row(
            children: [
              // Icon Container
              Container(
                padding: const EdgeInsets.all(AppConstants.itemSpacing), // Use itemSpacing
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall), // Smaller radius for inner container
                  gradient: iconContainerGradient != null
                      ? LinearGradient(colors: iconContainerGradient!)
                      : defaultGradient,
                ),
                child: Icon(
                  icon,
                  color: colorScheme.onPrimary, // Icon color on primary gradient
                  size: AppConstants.iconSize, // Use theme constant
                ),
              ),
              const SizedBox(width: AppConstants.mediumSpacing), // Consistent spacing
              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith( // Use theme text style
                        fontWeight: FontWeight.w600, // Keep bold override
                        color: colorScheme.onSurface, // Use onSurface color
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.smallSpacing / 2),
                      Text(
                        subtitle!,
                        style: textTheme.bodyMedium?.copyWith( // Use theme text style
                          color: colorScheme.onSurfaceVariant, // Use secondary text color
                        ),
                        maxLines: 2, // Allow subtitle to wrap
                        overflow: TextOverflow.ellipsis,
                      ),
                    ]
                  ],
                ),
              ),
              // Trailing Icon
              Icon(
                Icons.arrow_forward_ios,
                color: colorScheme.onSurfaceVariant.withOpacity(0.6), // Use subtle color
                size: 16, // Consistent small size
              ),
            ],
          ),
        ),
      ),
    );
  }
}
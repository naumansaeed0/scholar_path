// lib/widgets/common/app_action_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class AppActionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const AppActionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radius)),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.mediumSpacing, horizontal: AppConstants.itemSpacing), // Reduced side padding slightly
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Icon
              Icon(icon, size: 28, color: colorScheme.primary),

              // --- FIX: Use fixed space instead of Spacer ---
              const SizedBox(height: AppConstants.smallSpacing * 1.5),

              // 2. Title (Allow wrapping into 2 lines)
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.start,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // 3. Subtitle
              if (subtitle != null)
                Flexible(
                  child: Text(
                    subtitle!,
                    textAlign: TextAlign.start,
                    style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

              const SizedBox(height: 4), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }
}



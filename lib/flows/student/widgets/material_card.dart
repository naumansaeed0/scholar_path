// lib/flows/student/common_widgets/material_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class MaterialCard extends StatelessWidget {
  const MaterialCard({
    super.key,
    required this.title,
    this.icon,
    required this.onTap,
    this.type,
    this.subtitle,
    this.iconColor,
    this.trailing, // <-- 1. ADD THIS PARAMETER
  });

  final String title;
  final IconData? icon;
  final VoidCallback onTap;
  final String? type;
  final String? subtitle;
  final Color? iconColor;
  final Widget? trailing; // <-- 1. ADD THIS PARAMETER

  IconData _getDefaultIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'pdf': return Icons.picture_as_pdf_outlined;
      case 'word': return Icons.description_outlined;
      case 'video': return Icons.videocam_outlined;
      default: return Icons.insert_drive_file_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final cardTheme = theme.cardTheme;

    final effectiveIcon = icon ?? _getDefaultIcon(type);
    final effectiveIconColor = iconColor ?? colorScheme.primary;

    return Card(
      elevation: cardTheme.elevation ?? AppConstants.cardElevation,
      shape: cardTheme.shape ?? RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
      ),
      color: cardTheme.color ?? colorScheme.surface,
      margin: const EdgeInsets.symmetric(vertical: AppConstants.smallSpacing / 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radius),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.itemSpacing),
          child: Row(
            children: [
              // Icon Container
              Container(
                padding: const EdgeInsets.all(AppConstants.smallSpacing),
                decoration: BoxDecoration(
                  color: effectiveIconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                ),
                child: Icon(
                  effectiveIcon,
                  color: effectiveIconColor,
                  size: AppConstants.iconSize,
                ),
              ),
              const SizedBox(width: AppConstants.itemSpacing),
              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (type != null) ...[
                      const SizedBox(height: AppConstants.smallSpacing / 2),
                      Text(
                        type!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.smallSpacing / 2),
                      Text(
                        subtitle!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // --- 2. ADD THIS LOGIC ---
              // Use the provided trailing widget, or default to the arrow
              trailing ??
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: colorScheme.onSurfaceVariant.withOpacity(0.6),
                  ),
              // -------------------------
            ],
          ),
        ),
      ),
    );
  }
}
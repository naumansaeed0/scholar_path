// lib/flows/teacher/widgets/library_material_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/models/material_model.dart';

class LibraryMaterialCard extends StatelessWidget {
  final MaterialModel material;
  final VoidCallback? onApprove;
  final VoidCallback? onDelete;

  const LibraryMaterialCard({
    super.key,
    required this.material,
    this.onApprove,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final cardTheme = theme.cardTheme;

    return Card(
      elevation: cardTheme.elevation ?? AppConstants.cardElevation,
      margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
      shape: cardTheme.shape ?? RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              material.title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary, // Use theme color
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              material.description,
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    icon: Icon(Icons.delete_outline, color: colorScheme.error),
                    tooltip: "Delete",
                  ),
                if (onApprove != null) ...[
                  const SizedBox(width: AppConstants.smallSpacing),
                  // Use a styled ElevatedButton for "Approve"
                  ElevatedButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text("Approve"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success, // Use defined success color
                      foregroundColor: Colors.white,
                      textStyle: textTheme.labelLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                ]
              ],
            )
          ],
        ),
      ),
    );
  }
}
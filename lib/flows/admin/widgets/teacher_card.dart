// lib/flows/admin/widgets/teacher_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/models/teacher_model.dart'; // Import model

class TeacherCard extends StatelessWidget {
  final Teacher teacher; // Use the model, not a Map
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TeacherCard({
    super.key,
    required this.teacher, // Changed parameter
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final cardTheme = theme.cardTheme;

    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: AppConstants.smallSpacing,
        horizontal: AppConstants.screenPadding,
      ),
      elevation: cardTheme.elevation,
      shape: cardTheme.shape,
      child: ListTile(
        leading: CircleAvatar( // Use CircleAvatar
          backgroundColor: colorScheme.primary.withOpacity(0.1),
          // Use 'school' icon for teachers to differentiate
          child: const Icon(Icons.school_outlined, color: AppColors.primary),
        ),
        title: Text(
          teacher.name, // Use model property
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          teacher.email, // Use model property
          style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onDelete != null)
              IconButton(
                icon: Icon(Icons.delete_outline, color: colorScheme.error),
                onPressed: onDelete,
                tooltip: 'Delete Teacher',
              ),
            Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant.withOpacity(0.6)),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
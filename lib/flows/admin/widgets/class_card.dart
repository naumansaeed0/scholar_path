// lib/flows/admin/widgets/class_card.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/models/class_model.dart';

class ClassCard extends StatelessWidget {
  final ClassModel classData;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final String semesterName;
  final String teacherName;

  const ClassCard({
    super.key,
    required this.classData,
    required this.semesterName,
    required this.teacherName,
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
      shape: cardTheme.shape,
      elevation: cardTheme.elevation,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.mediumSpacing), // Consistent padding
          child: Row(
            children: [
              CircleAvatar( // Changed to CircleAvatar for better UI
                backgroundColor: colorScheme.primary.withOpacity(0.1),
                child: Icon(
                  Icons.school_outlined, // Use outline icon
                  size: AppConstants.iconSize,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppConstants.mediumSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classData.name,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppConstants.smallSpacing),

                    if (semesterName.isNotEmpty)
                      _buildInfoRow(theme, Icons.calendar_today_outlined, 'Semester: $semesterName'),
                    if (teacherName.isNotEmpty)
                      _buildInfoRow(theme, Icons.person_outline, 'Teacher: $teacherName'),

                    const SizedBox(height: AppConstants.itemSpacing),

                    // Stats row
                    Row(
                      children: [
                        _buildStatChip(theme, Icons.people_outline, '${classData.studentIds.length} students'),
                        const SizedBox(width: AppConstants.smallSpacing),
                        _buildStatChip(theme, Icons.quiz_outlined, '${classData.quizIds.length} quizzes'),
                      ],
                    ),
                  ],
                ),
              ),

              if (onDelete != null)
                IconButton(
                  icon: Icon(Icons.delete_outline, color: colorScheme.error),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(ThemeData theme, IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppConstants.smallSpacing),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildStatChip(ThemeData theme, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      ),
      child: Row(
        children: [
          Icon(icon, size: 12, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(text, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}
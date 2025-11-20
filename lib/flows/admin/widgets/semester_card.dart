// lib/flows/admin/widgets/semester_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import for date formatting
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/models/semester_model.dart';

class SemesterCard extends StatelessWidget {
  final Semester semester;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final String status;
  final int classCount;

  const SemesterCard({
    super.key,
    required this.semester,
    required this.status,
    required this.classCount,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final cardTheme = theme.cardTheme;
    final String formattedStart = DateFormat.yMMMd().format(semester.startDate);
    final String formattedEnd = DateFormat.yMMMd().format(semester.endDate);

    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: AppConstants.smallSpacing,
        horizontal: AppConstants.screenPadding,
      ),
      shape: cardTheme.shape,
      elevation: cardTheme.elevation,
      child: ListTile(
        leading: CircleAvatar( // Changed to CircleAvatar
          backgroundColor: colorScheme.primary.withOpacity(0.1),
          child: Icon(Icons.calendar_month_outlined, color: colorScheme.primary),
        ),
        title: Text(
          semester.name,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              "$formattedStart - $formattedEnd",
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppConstants.smallSpacing / 2),
            Text(
              "Status: $status  •  Classes: $classCount",
              style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        onTap: onTap,
        trailing: onDelete != null
            ? IconButton(
          icon: Icon(Icons.delete_outline, color: colorScheme.error),
          onPressed: onDelete,
        )
            : const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
// lib/flows/admin/widgets/semester_card.dart (FIXED AND COMPLETE)

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_fonts.dart';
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
    String _formatDate(DateTime date) {
      return "${date.day}/${date.month}/${date.year}";
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        leading: const Icon(Icons.calendar_month, color: AppColors.primary),
        title: Text(
          semester.name,
          style: AppFonts.titleLarge,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Start: ${_formatDate(semester.startDate)}", style: AppFonts.bodyMedium),
            Text("End: ${_formatDate(semester.endDate)}", style: AppFonts.bodyMedium),
            Text("Status: $status", style: AppFonts.bodyMedium),
            Text("Classes: $classCount", style: AppFonts.bodyMedium),
          ],
        ),
        onTap: onTap,
        trailing: onDelete != null
            ? IconButton(
                icon: const Icon(Icons.delete, color: AppColors.error),
                onPressed: onDelete,
              )
            : null,
      ),
    );
  }
}
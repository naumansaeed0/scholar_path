import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/models/semester_model.dart';

class SemesterCard extends StatelessWidget {
  final Semester semester;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const SemesterCard({
    super.key,
    required this.semester,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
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
            Text("Start: ${semester.startDate}", style: AppFonts.bodyMedium),
            Text("End: ${semester.endDate}", style: AppFonts.bodyMedium),
            Text("Status: ${semester.status}", style: AppFonts.bodyMedium),
            if (semester.classCount != null)
              Text("Classes: ${semester.classCount}", style: AppFonts.bodyMedium),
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

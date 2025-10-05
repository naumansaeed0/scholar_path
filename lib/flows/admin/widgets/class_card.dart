import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/app_constants.dart';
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
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      elevation: AppConstants.cardElevation,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.cardPadding),
          child: Row(
            children: [
              const Icon(
                Icons.school_rounded,
                size: AppConstants.iconSize,
                color: AppColors.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Class name
                    Text(
                      classData.name,
                      style: AppFonts.titleLarge,
                    ),
                    const SizedBox(height: 6),

                    // Semester
                    if (semesterName.isNotEmpty)
                      Text(
                        'Semester: $semesterName',
                        style: AppFonts.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                    // Teacher
                    if (teacherName.isNotEmpty)
                      Text(
                        'Teacher: $teacherName',
                        style: AppFonts.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                    const SizedBox(height: 8),

                    // Stats row
                    Row(
                      children: [
                        const Icon(Icons.person, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text('${classData.studentIds.length} students',
                            style: AppFonts.bodySmall),
                        const SizedBox(width: 12),
                        const Icon(Icons.quiz, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text('${classData.quizIds.length} quizzes',
                            style: AppFonts.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),

              if (onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.error),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

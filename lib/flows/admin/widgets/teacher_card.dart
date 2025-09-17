import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_fonts.dart';

class TeacherCard extends StatelessWidget {
  final Map<String, dynamic> teacherData;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TeacherCard({
    super.key,
    required this.teacherData,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        leading: const Icon(Icons.person, color: AppColors.primary),
        title: Text(
          teacherData['name'] ?? 'Unnamed',
          style: AppFonts.titleLarge,
        ),
        subtitle: Text(
          teacherData['email'] ?? 'No email',
          style: AppFonts.bodyMedium,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
              tooltip: 'Delete teacher',
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

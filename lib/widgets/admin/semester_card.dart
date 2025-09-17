import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:scholar_path/core/app_colors.dart';

class SemesterCard extends StatelessWidget {
  final Map<String, dynamic> semesterData;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const SemesterCard({
    super.key,
    required this.semesterData,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final start = (semesterData['startDate'] as Timestamp).toDate();
    final end = (semesterData['endDate'] as Timestamp).toDate();
    final formatter = DateFormat('MMM d, y');

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 40,
                color: AppColors.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      semesterData['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatter.format(start)} - ${formatter.format(end)}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, color: AppColors.primary),
                    onPressed: onTap,
                    tooltip: 'Edit Semester',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_rounded, color: Colors.red),
                    onPressed: onDelete,
                    tooltip: 'Delete Semester',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/app_constants.dart';

class AdminStatsCard extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;

  const AdminStatsCard({
    super.key,
    required this.label,
    required this.count,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.cardPadding),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label, style: AppFonts.bodyLarge),
            ),
            Text(
              count.toString(),
              style: AppFonts.headlineLarge.copyWith(color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}

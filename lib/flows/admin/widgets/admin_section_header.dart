import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/app_colors.dart';

class AdminSectionHeader extends StatelessWidget {
  final String title;

  const AdminSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
      child: Text(
        title,
        style: AppFonts.titleLarge.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}

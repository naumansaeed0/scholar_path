import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/app_constants.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing; // 👈 Added support for custom trailing widget

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: AppConstants.smallSpacing,
        horizontal: AppConstants.screenPadding,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: AppColors.primary,
          size: AppConstants.iconSize,
        ),
        title: Text(title, style: AppFonts.titleLarge),
        subtitle: subtitle != null
            ? Text(subtitle!, style: AppFonts.bodyMedium)
            : null,
        trailing: trailing ??
            const Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
            ),
        onTap: onTap,
      ),
    );
  }
}

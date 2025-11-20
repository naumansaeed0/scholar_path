// lib/flows/admin/widgets/settings_tile.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    // This widget is a ListTile, not a Card.
    // The original had a Card wrapper, which is unusual for a settings list.
    // I'll keep the Card for now, but a simple ListTile is often better.
    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: AppConstants.smallSpacing / 2,
        horizontal: AppConstants.screenPadding,
      ),
      elevation: theme.cardTheme.elevation,
      shape: theme.cardTheme.shape,
      child: ListTile(
        leading: Icon(
          icon,
          color: colorScheme.primary, // Use theme color
          size: AppConstants.iconSize,
        ),
        title: Text(title, style: textTheme.titleMedium), // Use theme style
        subtitle: subtitle != null
            ? Text(subtitle!, style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant))
            : null,
        trailing: trailing ??
            Icon(
              Icons.chevron_right,
              color: colorScheme.onSurfaceVariant.withOpacity(0.6), // Use theme color
            ),
        onTap: onTap,
      ),
    );
  }
}
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/widgets/admin/settings_tile.dart';

@RoutePage()
class SystemSettingsScreen extends StatelessWidget {
  const SystemSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 4.0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'General',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            SettingsTile(
              title: 'Enable Dark Mode',
              icon: Icons.dark_mode_rounded,
              trailing: Switch(
                value: false, // TODO: Implement dark mode logic
                onChanged: (value) {},
              ),
            ),
            const SizedBox(height: 8),
            SettingsTile(
              title: 'Notifications',
              icon: Icons.notifications_rounded,
              onTap: () {
                // TODO: Navigate to notification settings
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Data Management',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            SettingsTile(
              title: 'Export Data',
              icon: Icons.cloud_download_rounded,
              onTap: () {
                // TODO: Implement data export logic
              },
            ),
            const SizedBox(height: 8),
            SettingsTile(
              title: 'View Logs',
              icon: Icons.storage_rounded,
              onTap: () {
                // TODO: Navigate to logs screen
              },
            ),
          ],
        ),
      ),
    );
  }
}
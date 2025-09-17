import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/flows/admin/widgets/settings_tile.dart';

@RoutePage()
class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'System Settings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        elevation: 4.0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // General Section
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
                value: false, // TODO: Hook up dark mode state
                onChanged: (value) {
                  // TODO: Implement dark mode toggle
                },
              ),
            ),
            const SizedBox(height: 10),
            SettingsTile(
              title: 'Notifications',
              icon: Icons.notifications_rounded,
              onTap: () {
                // TODO: Navigate to notifications settings
              },
            ),

            const SizedBox(height: 30),

            // Data Management Section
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
                // TODO: Implement data export functionality
              },
            ),
            const SizedBox(height: 10),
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

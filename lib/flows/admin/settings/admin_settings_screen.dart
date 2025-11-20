// lib/flows/admin/settings/admin_settings_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/settings_tile.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/admin_model.dart';
import 'package:scholar_path/services/admin_service.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/theme_service.dart'; // Needed for Dark Mode
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});
  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  Admin? _admin;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAdminData());
  }

  void _loadAdminData() {
    if (!mounted) return;
    final authService = context.read<AuthService>();
    final adminService = context.read<AdminService>();
    final user = authService.firebaseUser;

    if (user != null) {
      // Even if DB doc is missing, we show the UI
      final admin = adminService.getAdmin(user.uid);
      setState(() {
        _admin = admin;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await context.read<AuthService>().signOut();
    if (mounted) context.router.replaceAll([const RoleSelectionRoute()]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      drawer: const CommonDrawer(),
      body: _loading
          ? const LoadingIndicator()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(theme),
            const SizedBox(height: AppConstants.largeSpacing),

            _buildSectionHeader("Preferences", theme),
            _buildThemeToggle(theme),

            const SizedBox(height: AppConstants.largeSpacing),
            _buildSectionHeader("Account", theme),
            SettingsTile(
              icon: Icons.lock_reset_outlined,
              title: "Reset Password",
              subtitle: "Send password reset email",
              onTap: () { /* Implement Send Reset Logic */ },
            ),
            SettingsTile(
              icon: Icons.notifications_outlined,
              title: "Notifications",
              subtitle: "Manage alerts",
              onTap: () {},
            ),

            const SizedBox(height: AppConstants.largeSpacing),
            _buildSectionHeader("Danger Zone", theme),
            _buildLogoutTile(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(ThemeData theme) {
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(Icons.admin_panel_settings, color: theme.colorScheme.primary, size: 30),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_admin?.name ?? "Administrator", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(_admin?.email ?? "admin@scholarpath.com", style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        )
      ],
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2
        ),
      ),
    );
  }

  Widget _buildThemeToggle(ThemeData theme) {
    return Card(
      elevation: 0, // Flat card for settings
      color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
      margin: const EdgeInsets.only(bottom: 8),
      child: Consumer<ThemeService>(
        builder: (context, themeService, _) {
          return SwitchListTile(
            secondary: Icon(
                themeService.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: theme.colorScheme.primary
            ),
            title: const Text("Dark Mode"),
            value: themeService.isDarkMode,
            onChanged: (val) => themeService.toggleTheme(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          );
        },
      ),
    );
  }

  Widget _buildLogoutTile(ThemeData theme) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.errorContainer.withOpacity(0.2),
      child: ListTile(
        leading: Icon(Icons.logout, color: theme.colorScheme.error),
        title: Text("Logout", style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.bold)),
        onTap: () {
          showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text("Logout"),
                content: const Text("Are you sure?"),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
                  TextButton(onPressed: () { Navigator.pop(ctx); _logout(); }, child: const Text("Logout")),
                ],
              )
          );
        },
      ),
    );
  }
}
// lib/flows/common/role_selection_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  /// Builds a tappable card for selecting a user role.
  Widget _buildRoleCard(
      BuildContext context, {
        required String title,
        required IconData icon,
        required VoidCallback onTap,
      }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final cardTheme = theme.cardTheme;

    return Card(
      // Use theme properties for card
      elevation: cardTheme.elevation ?? AppConstants.cardElevation,
      shape: cardTheme.shape ?? RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: AppConstants.screenPadding,
              vertical: AppConstants.largeSpacing), // Adjusted padding
          child: Column(
            mainAxisSize: MainAxisSize.min, // Fit content
            children: [
              // Icon Container with theme color
              Container(
                padding: const EdgeInsets.all(AppConstants.itemSpacing * 1.5), // Larger padding
                decoration: BoxDecoration(
                  // Use primary color with low opacity
                  color: colorScheme.primary.withOpacity(0.1),
                  // Use large radius from theme constants
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
                child: Icon(
                    icon,
                    size: 48, // Consistent icon size
                    color: colorScheme.primary), // Use primary color
              ),
              SizedBox(height: AppConstants.mediumSpacing),
              Text(
                title,
                // Use theme text style
                style: textTheme.titleLarge?.copyWith(
                  color: colorScheme.onSurface, // Use onSurface color
                  fontWeight: FontWeight.w600, // Slightly bolder
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // Get theme
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background, // Use theme background
      appBar: AppBar(
        // Use AppBar theme defaults
        title: const Text('Select Your Role'),
        centerTitle: true,
        // Let the theme handle background, elevation, text styles
        backgroundColor: Colors.transparent, // Make AppBar transparent
        elevation: 0,
        foregroundColor: colorScheme.onBackground, // Ensure icons/text are visible
      ),
      body: SafeArea( // Ensure content is within safe area
        child: Center(
          child: SingleChildScrollView( // Allow scrolling on smaller devices
            padding: const EdgeInsets.all(AppConstants.screenPadding * 1.5), // More padding
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Welcome!',
                  // Use theme display style
                  style: textTheme.headlineLarge?.copyWith(
                    color: colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.itemSpacing),
                Text(
                  'Please select your role to continue.',
                  // Use theme body style with secondary color
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppConstants.largeSpacing * 2.5), // More spacing

                // Responsive Layout for Role Cards
                LayoutBuilder(
                  builder: (context, constraints) {
                    // Use a simpler breakpoint, adjust as needed
                    final bool isWide = constraints.maxWidth > 650;

                    // Common data for cards
                    final roles = [
                      {'title': 'Student', 'icon': Icons.school_outlined, 'route': const StudentLoginRoute()},
                      {'title': 'Teacher', 'icon': Icons.person_outline, 'route': const TeacherLoginRoute()},
                      {'title': 'Admin', 'icon': Icons.admin_panel_settings_outlined, 'route': const AdminLoginRoute()},
                    ];

                    // Build the cards
                    final cards = roles.map((role) => Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? AppConstants.itemSpacing : 0,
                        vertical: isWide ? 0 : AppConstants.itemSpacing,
                      ),
                      child: SizedBox(
                        // Make cards expand vertically in Column, fixed width in Row
                        width: isWide ? 200 : double.infinity,
                        child: _buildRoleCard(
                          context,
                          title: role['title'] as String,
                          icon: role['icon'] as IconData,
                          onTap: () => context.router.push(role['route'] as PageRouteInfo),
                        ),
                      ),
                    )).toList();

                    // Display as Row or Column
                    return isWide
                        ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: cards,
                    )
                        : Column(
                      mainAxisSize: MainAxisSize.min, // Important for Column in Center
                      children: cards,
                    );
                  },
                ),
                SizedBox(height: AppConstants.largeSpacing), // Spacing at bottom
              ],
            ),
          ),
        ),
      ),
    );
  }
}
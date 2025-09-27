import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  Widget _roleCard(BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPaddingLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Container for the icon with a background color
              Container(
                padding: const EdgeInsets.all(AppConstants.itemSpacing),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
                child: Icon(icon, size: 48, color: AppColors.primary),
              ),
              const SizedBox(height: AppConstants.mediumSpacing),
              Text(
                title,
                style: AppFonts.titleLarge.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Your Role'),
        centerTitle: true,
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: AppFonts.titleLarge.copyWith(color: AppColors.textPrimary),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPaddingLarge),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Welcome!',
                  style: AppFonts.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.smallSpacing),
                Text(
                  'Please select your role to continue.',
                  style: AppFonts.bodyLarge.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.largeSpacing * 2),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 700;
                    if (isWide) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildRoleCardWithSpacing(context, 'Student', Icons.school_rounded, () => context.router.push(const StudentLoginRoute())),
                          _buildRoleCardWithSpacing(context, 'Teacher', Icons.person_rounded, () => context.router.push(const TeacherLoginRoute())),
                          _buildRoleCardWithSpacing(context, 'Admin', Icons.admin_panel_settings_rounded, () => context.router.push(const AdminLoginRoute())),
                        ],
                      );
                    } else {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildRoleCardWithSpacing(context, 'Student', Icons.school_rounded, () => context.router.push(const StudentLoginRoute()), isVertical: true),
                          _buildRoleCardWithSpacing(context, 'Teacher', Icons.person_rounded, () => context.router.push(const TeacherLoginRoute()), isVertical: true),
                          _buildRoleCardWithSpacing(context, 'Admin', Icons.admin_panel_settings_rounded, () => context.router.push(const AdminLoginRoute()), isVertical: true),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCardWithSpacing(BuildContext context, String title, IconData icon, VoidCallback onTap, {bool isVertical = false}) {
    return Padding(
      padding: isVertical
          ? const EdgeInsets.symmetric(vertical: AppConstants.itemSpacing)
          : const EdgeInsets.symmetric(horizontal: AppConstants.itemSpacing),
      child: SizedBox(
        width: isVertical ? double.infinity : 200,
        child: _roleCard(
          context,
          title: title,
          icon: icon,
          onTap: onTap,
        ),
      ),
    );
  }
}



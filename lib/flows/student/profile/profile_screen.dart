// lib/flows/student/profile/profile_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/theme_service.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';

@RoutePage()
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoadingAction = false;
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
            CurvedAnimation(
                parent: _animationController, curve: Curves.easeOutCubic));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEditDataIfNeeded();
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _loadEditDataIfNeeded() {
    final student = context.read<DashboardViewModel>().currentStudent;
    if (student != null) {
      _nameController.text = student.name;
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoadingAction = true);
    final studentService = context.read<StudentService>();
    final authService = context.read<AuthService>();
    final dashboardVM = context.read<DashboardViewModel>();

    try {
      final currentStudent = dashboardVM.currentStudent;
      final user = authService.firebaseUser;

      if (user != null && currentStudent != null) {
        final updatedStudent = currentStudent.copyWith(
          name: _nameController.text.trim(),
        );
        await studentService.updateStudent(updatedStudent);

        await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);

        if (mounted) {
          setState(() => _isEditing = false);
          _showFeedbackSnackBar('Profile updated successfully!',
              isError: false);
        }
      } else {
        throw Exception("User data not available.");
      }
    } catch (e) {
      if (mounted) {
        _showFeedbackSnackBar('Error updating profile: ${e.toString()}',
            isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoadingAction = false);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge)),
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            child: Text('Logout',
                style: TextStyle(color: Theme.of(context).colorScheme.onError)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final authService = context.read<AuthService>();
      await authService.signOut();

      if (mounted) {
        context.router.replaceAll([const RoleSelectionRoute()]);
      }
    }
  }

  Future<void> _sendPasswordResetEmail() async {
    final authService = context.read<AuthService>();
    final userEmail = authService.firebaseUser?.email;

    if (userEmail == null) {
      _showFeedbackSnackBar('Could not get user email.', isError: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Password'),
        content: Text('Send a password reset link to $userEmail?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Send Link')),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoadingAction = true);
    try {
      await authService.sendPasswordResetEmail(email: userEmail);
      if (mounted) {
        _showFeedbackSnackBar('Password reset email sent successfully.',
            isError: false);
      }
    } catch (e) {
      if (mounted) {
        _showFeedbackSnackBar('Failed to send reset email: ${e.toString()}',
            isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoadingAction = false);
    }
  }

  void _showFeedbackSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Theme.of(context).colorScheme.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardVM = context.watch<DashboardViewModel>();
    final student = dashboardVM.currentStudent;
    final theme = Theme.of(context);

    if (student == null) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Profile'),
          centerTitle: true,
        ),
        body: const LoadingIndicator(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(_isEditing ? 'Edit Profile' : 'Profile'),
        centerTitle: true,
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Cancel Edit',
              onPressed: () => setState(() => _isEditing = false),
            )
          else
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Profile',
              onPressed: () {
                _loadEditDataIfNeeded();
                setState(() => _isEditing = true);
              },
            ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: _isEditing
              ? _buildEditProfileView(student, theme)
              : _buildProfileView(student, dashboardVM, theme),
        ),
      ),
    );
  }

  Widget _buildEditProfileView(Student student, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final inputTheme = theme.inputDecorationTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Edit Information',
                style: textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppConstants.mediumSpacing),
            CustomTextField(
              controller: _nameController,
              label: 'Full Name',
              icon: Icons.person_outline,
              validator: Validators.validateName,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            TextFormField(
              initialValue: student.email,
              enabled: false,
              style: textTheme.bodyLarge
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
              decoration: InputDecoration(
                labelText: 'Email (Cannot Change)',
                prefixIcon: Icon(Icons.email_outlined,
                    color: colorScheme.onSurfaceVariant),
                filled: inputTheme.filled,
                fillColor: theme.disabledColor.withOpacity(0.04),
                border: inputTheme.border,
                enabledBorder: inputTheme.enabledBorder,
                disabledBorder: inputTheme.disabledBorder ?? inputTheme.border,
                labelStyle: inputTheme.labelStyle
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
                contentPadding: inputTheme.contentPadding,
              ),
            ),
            const SizedBox(height: AppConstants.largeSpacing * 1.5),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoadingAction
                        ? null
                        : () => setState(() => _isEditing = false),
                    style: theme.outlinedButtonTheme.style,
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: AppConstants.mediumSpacing),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoadingAction ? null : _updateProfile,
                    style: theme.elevatedButtonTheme.style,
                    child: _isLoadingAction
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Save Changes'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.largeSpacing),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileView(
      Student student, DashboardViewModel dashboardVM, ThemeData theme) {
    return RefreshIndicator(
      onRefresh: () =>
          dashboardVM.loadCurrentStudent(student.id, forceRefresh: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileHeader(student, theme),
            const SizedBox(height: AppConstants.largeSpacing),
            _buildLearningMasterySection(dashboardVM, theme),
            const SizedBox(height: AppConstants.largeSpacing),
            _buildStatsCards(student, theme),
            const SizedBox(height: AppConstants.largeSpacing),
            _buildSettingsSection(theme),
            const SizedBox(height: AppConstants.largeSpacing),
            _buildPreferencesSection(theme),
            const SizedBox(height: AppConstants.largeSpacing),
            _buildDangerZone(theme),
            const SizedBox(height: AppConstants.largeSpacing),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(Student student, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    Widget avatarChild =
        Icon(Icons.person_outline, size: 50, color: colorScheme.onPrimary);
    if (student.profileImageUrl != null &&
        student.profileImageUrl!.isNotEmpty) {
      avatarChild = ClipOval(
        child: Image.network(
          student.profileImageUrl!,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
                child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
              strokeWidth: 2,
              color: colorScheme.onPrimary,
            ));
          },
          errorBuilder: (context, error, stackTrace) => Icon(
              Icons.person_outline,
              size: 50,
              color: colorScheme.onPrimary),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppConstants.largeSpacing),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        boxShadow: [
          BoxShadow(
              color: colorScheme.primary.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: avatarChild),
          const SizedBox(height: AppConstants.mediumSpacing),
          Text(
            student.name,
            style: textTheme.headlineSmall?.copyWith(
                color: colorScheme.onPrimary, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.smallSpacing / 2),
          Text(
            student.email,
            style: textTheme.bodyLarge
                ?.copyWith(color: colorScheme.onPrimary.withOpacity(0.8)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.itemSpacing),
          Chip(
            label: Text('STUDENT',
                style:
                    textTheme.labelSmall?.copyWith(color: colorScheme.primary)),
            backgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          ),
        ],
      ),
    );
  }

  Widget _buildLearningMasterySection(
      DashboardViewModel dashboardVM, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final masteryScore = dashboardVM.overallMasteryScore;
    final progressValue = masteryScore / 100.0;
    final scoreColor = masteryScore >= 80
        ? AppColors.success
        : (masteryScore >= 60 ? AppColors.warning : colorScheme.error);

    return Container(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Learning Mastery',
                style: textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppConstants.mediumSpacing),
            Row(
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                          value: progressValue,
                          strokeWidth: 10,
                          backgroundColor: colorScheme.surfaceVariant,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(scoreColor)),
                      Text('${masteryScore.toStringAsFixed(0)}%',
                          style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold, color: scoreColor)),
                    ],
                  ),
                ),
                const SizedBox(width: AppConstants.largeSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMasteryInfoRow(
                          Icons.quiz_outlined,
                          'Quiz Performance',
                          '${dashboardVM.quizResults.length} attempts',
                          theme),
                      const SizedBox(height: AppConstants.itemSpacing),
                      _buildMasteryInfoRow(
                          Icons.trending_up,
                          'Progress Level',
                          masteryScore >= 80
                              ? 'Excellent'
                              : (masteryScore >= 60
                                  ? 'Good'
                                  : 'Needs Improvement'),
                          theme),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ));
  }

  Widget _buildMasteryInfoRow(
      IconData icon, String title, String value, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: AppConstants.smallSpacing),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.labelLarge),
              Text(value,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards(Student student, ThemeData theme) {
    final yearsJoined = DateTime.now().year - student.joinedAt.year;
    final joinText = yearsJoined <= 0
        ? '< 1 Year'
        : '$yearsJoined Year${yearsJoined > 1 ? 's' : ''}';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Expanded(
            child: _buildStatCard('Classes', '${student.classIds.length}',
                Icons.class_outlined, theme.colorScheme.primary, theme)),
        const SizedBox(width: AppConstants.itemSpacing),
        Expanded(
            child: _buildStatCard('Semester', 'Current', Icons.school_outlined,
                AppColors.success, theme)),
        const SizedBox(width: AppConstants.itemSpacing),
        Expanded(
            child: _buildStatCard('Joined', joinText,
                Icons.calendar_today_outlined, AppColors.warning, theme)),
      ],
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(
          vertical: AppConstants.mediumSpacing,
          horizontal: AppConstants.smallSpacing),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radius),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3))
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: AppConstants.smallSpacing),
          Text(value,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold, color: color)),
          Text(title,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(ThemeData theme) {
    return _buildSectionCard('Settings', theme, [
      _buildSettingsTile(
          'Edit Profile', 'Update your name', Icons.person_outline, theme, () {
        _loadEditDataIfNeeded();
        setState(() => _isEditing = true);
      }),
      _buildSettingsTile('Notifications', 'Manage app alerts',
          Icons.notifications_outlined, theme, _showNotificationsSettings),
      _buildSettingsTile('Privacy & Security', 'Manage account security',
          Icons.privacy_tip_outlined, theme, _showPrivacySettings),
      _buildSettingsTile('Reset Password', 'Send password reset link',
          Icons.lock_reset_outlined, theme, _sendPasswordResetEmail),
    ]);
  }

  Widget _buildPreferencesSection(ThemeData theme) {
    return _buildSectionCard('Preferences', theme, [
      _buildThemeToggle(theme),
      _buildSettingsTile(
          'Language',
          'English (US)',
          Icons.language_outlined,
          theme,
          () => _showFeedbackSnackBar('Language settings coming soon',
              isError: false)),
      _buildSettingsTile(
          'Accessibility',
          'Adjust display options',
          Icons.accessibility_new_outlined,
          theme,
          () => _showFeedbackSnackBar('Accessibility settings coming soon',
              isError: false)),
    ]);
  }

  Widget _buildThemeToggle(ThemeData theme) {
    return Consumer<ThemeService>(builder: (context, themeService, _) {
      final isDark = themeService.isDarkMode;
      return SwitchListTile(
        secondary: Icon(
            isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            color: theme.colorScheme.primary),
        title: const Text('Theme'),
        subtitle: Text(isDark ? 'Dark Mode' : 'Light Mode'),
        value: isDark,
        onChanged: (value) => context.read<ThemeService>().toggleTheme(),
        activeColor: theme.colorScheme.primary,
      );
    });
  }

  Widget _buildDangerZone(ThemeData theme) {
    return _buildSectionCard('Account Actions', theme, [
      _buildSettingsTile(
          'Logout', 'Sign out of your account', Icons.logout, theme, _logout,
          isDestructive: true),
    ]);
  }

  Widget _buildSectionCard(
      String title, ThemeData theme, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 5))
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
                left: AppConstants.mediumSpacing,
                right: AppConstants.mediumSpacing,
                top: AppConstants.mediumSpacing,
                bottom: AppConstants.smallSpacing),
            child: Text(title,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: children.length,
            itemBuilder: (context, index) => children[index],
            separatorBuilder: (context, index) => Divider(
                height: 1,
                indent: 56,
                color: theme.dividerColor.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(String title, String subtitle, IconData icon,
      ThemeData theme, VoidCallback onTap,
      {bool isDestructive = false}) {
    final color =
        isDestructive ? theme.colorScheme.error : theme.colorScheme.primary;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title,
          style: theme.textTheme.bodyLarge
              ?.copyWith(color: isDestructive ? color : null)),
      subtitle: Text(subtitle,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      trailing: Icon(Icons.arrow_forward_ios,
          size: 16, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.6)),
      onTap: onTap,
      dense: true,
    );
  }

  void _showNotificationsSettings() {
    showModalBottomSheet(
        context: context,
        builder: (context) => Container(
            padding: const EdgeInsets.all(20),
            child: const Text("Notification Settings (Coming Soon)")));
  }

  void _showPrivacySettings() {
    showModalBottomSheet(
        context: context,
        builder: (context) => Container(
            padding: const EdgeInsets.all(20),
            child: const Text("Privacy Settings (Coming Soon)")));
  }
}

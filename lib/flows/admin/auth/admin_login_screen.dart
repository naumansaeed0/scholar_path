import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/admin_model.dart';
import 'package:scholar_path/services/admin_service.dart';

@RoutePage()
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _adminIdController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _adminService = AdminService();

  bool _isLoading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final adminId = _adminIdController.text.trim();

      // ✅ Fetch admin by ID from Firestore
      final Admin? admin = await _adminService.getAdmin(adminId);

      if (admin != null) {
        if (mounted) {
          context.router.replace(const AdminDashboardRoute());
        }
      } else {
        _showError("Invalid Admin ID");
      }
    } catch (e) {
      _showError("Login failed: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Login'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: AppConstants.appBarElevation,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.screenPaddingLarge),
          child: _buildLoginForm(),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.admin_panel_settings_rounded,
            size: 100,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppConstants.itemSpacing),
          Text(
            'Welcome Admin!',
            textAlign: TextAlign.center,
            style: AppFonts.displayMedium.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppConstants.smallSpacing),
          Text(
            'Enter your Admin ID to continue',
            textAlign: TextAlign.center,
            style: AppFonts.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppConstants.screenPaddingLarge),
          TextFormField(
            controller: _adminIdController,
            decoration: const InputDecoration(
              labelText: 'Admin ID',
              prefixIcon: Icon(Icons.person, color: AppColors.primary),
            ),
            validator: (value) =>
            (value == null || value.isEmpty) ? 'Please enter Admin ID' : null,
          ),
          const SizedBox(height: AppConstants.screenPaddingLarge),
          ElevatedButton(
            onPressed: _isLoading ? null : _login,
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Login'),
          ),
        ],
      ),
    );
  }
}

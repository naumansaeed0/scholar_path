import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/user_model.dart';
import 'package:scholar_path/repositories/user_repository.dart';
import 'package:scholar_path/widgets/custom_button.dart';
import 'package:scholar_path/widgets/dashboard_card.dart';

class HomeScreen extends StatefulWidget {
  final Function(int index)? onNavigateToTab;
  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _userRepo = UserRepository();
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        final user = await _userRepo.getUserProfile(currentUser.uid);
        setState(() {
          _user = user;
        });
      }
    } catch (e) {
      debugPrint("Error loading user: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Greeting Section ---
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                  child: Icon(Icons.person,
                      color: theme.primaryColor, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${_user?.firstName ?? "Learner"} 👋',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Welcome back to your learning journey!',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // --- AI Recommendation ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.primaryColor.withValues(alpha: 0.1),
                    Colors.white
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: theme.primaryColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb, size: 48, color: theme.primaryColor),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Learning Recommendation',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Based on your recent quizzes, we recommend reviewing **Chapter 3: Data Structures**.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        CustomButton(
                          text: 'Start Review',
                          onPressed: () => widget.onNavigateToTab?.call(1),
                          fullWidth: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // --- Quick Access ---
            Text(
              'Quick Access',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1,
              children: [
                DashboardCard(
                  title: 'Study Materials',
                  icon: Icons.book,
                  onTap: () => widget.onNavigateToTab?.call(1),
                  color: Colors.lightBlue.shade600,
                ),
                DashboardCard(
                  title: 'Take a Quiz',
                  icon: Icons.quiz,
                  onTap: () => widget.onNavigateToTab?.call(2),
                  color: Colors.orange.shade600,
                ),
                DashboardCard(
                  title: 'Track Progress',
                  icon: Icons.bar_chart,
                  onTap: () => widget.onNavigateToTab?.call(3),
                  color: Colors.green.shade600,
                ),
                DashboardCard(
                  title: 'Upload Material',
                  icon: Icons.upload_file,
                  onTap: () {
                    context.router.push(const UploadMaterialRoute());
                  },
                  color: Colors.purple.shade600,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // --- Recent Activity (still static for now) ---
            Text(
              'Recent Activity',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildActivityCard(
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              title: 'Completed "Introduction to Flutter" Quiz',
              subtitle: 'Score: 85%',
              context: context,
            ),
            const SizedBox(height: 12),
            _buildActivityCard(
              icon: Icons.file_copy_outlined,
              iconColor: Colors.blue,
              title: 'Uploaded "Quantum Physics Notes"',
              subtitle: 'Category: Science',
              context: context,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required BuildContext context,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: iconColor.withValues(alpha: 0.1),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios,
            size: 16, color: Colors.grey),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('View details for "$title"')),
          );
        },
      ),
    );
  }
}

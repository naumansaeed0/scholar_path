import 'dart:ui';
import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/user_model.dart';
import 'package:scholar_path/repositories/user_repository.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/widgets/profile/action_card.dart';
import 'package:scholar_path/widgets/profile/glass_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final AuthService _authService = AuthService();
  final UserRepository _userRepo = UserRepository();

  bool _showProfileInAppBar = false;
  bool _isLoggingOut = false;
  bool _isLoading = true;

  UserModel? _user;

  final int totalQuizzes = 10;
  final int completedQuizzes = 7;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _scrollController.addListener(_onScroll);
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
      debugPrint("Error fetching user profile: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onScroll() {
    const threshold = 200.0;
    if (_scrollController.offset > threshold && !_showProfileInAppBar) {
      if (mounted) {
        setState(() => _showProfileInAppBar = true);
        _fadeController.forward();
      }
    } else if (_scrollController.offset <= threshold && _showProfileInAppBar) {
      if (mounted) {
        setState(() => _showProfileInAppBar = false);
        _fadeController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    if (!mounted) return;
    setState(() => _isLoggingOut = true);
    try {
      await _authService.signOut();
      if (mounted) {
        context.router.replaceAll([const LoginRoute()]);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double completionRate =
    totalQuizzes > 0 ? completedQuizzes / totalQuizzes : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: !_showProfileInAppBar,
        flexibleSpace: _showProfileInAppBar
            ? ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
        )
            : null,
        leading: _showProfileInAppBar
            ? FadeTransition(
          opacity: _fadeAnimation,
          child: CircleAvatar(
            key: const ValueKey('appBarProfileAvatar'),
            radius: 20,
            backgroundImage: const NetworkImage(
                'https://via.placeholder.com/150'), // replace later with user.profilePic
          ),
        )
            : null,
        title: _showProfileInAppBar
            ? FadeTransition(
          opacity: _fadeAnimation,
          child: Text(
            _user?.firstName ?? "User",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        )
            : const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
          ),
        ),
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 120, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Profile Header
                GlassCard(
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Colors.cyan.withOpacity(0.3),
                              Colors.purple.withOpacity(0.3),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.cyan.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const CircleAvatar(
                          key: ValueKey('mainProfileAvatar'),
                          radius: 60,
                          backgroundImage: NetworkImage(
                              'https://via.placeholder.com/150'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "${_user?.firstName ?? "Loading..."} ${_user?.lastName ?? ""}",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _user?.email ?? "",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatItem('Quizzes', '$totalQuizzes'),
                          _buildStatItem(
                              'Completed', '$completedQuizzes'),
                          _buildStatItem('Hours', '42'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Progress
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.green.withOpacity(0.3),
                                  Colors.teal.withOpacity(0.3),
                                ],
                              ),
                            ),
                            child: const Icon(Icons.trending_up,
                                color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 16),
                          const Text(
                            'Quiz Progress',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '${(completionRate * 100).toStringAsFixed(1)}% Completed',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 12,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Stack(
                              children: [
                                Container(
                                  width:
                                  constraints.maxWidth * completionRate,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                    BorderRadius.circular(6),
                                    gradient: const LinearGradient(
                                      colors: [Colors.cyan, Colors.purple],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                        Colors.cyan.withOpacity(0.5),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Other Cards
                ActionCard(
                  icon: Icons.settings,
                  title: 'Settings',
                  subtitle: 'Customize your preferences',
                  iconContainerGradient: [
                    Colors.purple.withOpacity(0.3),
                    Colors.pink.withOpacity(0.3),
                  ],
                  onTap: () {
                    context.router.push(const SettingsRoute());
                  },
                ),
                const SizedBox(height: 16),
                ActionCard(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'Manage your alerts',
                  iconContainerGradient: [
                    Colors.blue.withOpacity(0.3),
                    Colors.cyan.withOpacity(0.3),
                  ],
                  onTap: () {},
                ),
                const SizedBox(height: 16),
                ActionCard(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  subtitle: 'Get assistance when needed',
                  iconContainerGradient: [
                    Colors.green.withOpacity(0.3),
                    Colors.teal.withOpacity(0.3),
                  ],
                  onTap: () {},
                ),
                const SizedBox(height: 16),
                ActionCard(
                  icon: Icons.logout,
                  title: 'Logout',
                  subtitle: _isLoggingOut
                      ? 'Logging out...'
                      : 'Sign out of your account',
                  iconContainerGradient: [
                    Colors.red.withOpacity(0.3),
                    Colors.orange.withOpacity(0.3),
                  ],
                  onTap: _handleLogout,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

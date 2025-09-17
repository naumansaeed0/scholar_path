import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:scholar_path/widgets/profile/action_card.dart';
import 'package:scholar_path/widgets/profile/glass_card.dart';
import 'package:auto_route/auto_route.dart';

@RoutePage()
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF0A0A0A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => context.router.pop(),
        ),
        flexibleSpace: ClipRRect(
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
        ),
      ),
      body: Container(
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 120, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Section
              const Text(
                'Account',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ActionCard(
                icon: Icons.person,
                title: 'Edit Profile',
                subtitle: 'Change your username and other details',
                iconContainerGradient: [
                  Colors.purple.withOpacity(0.3),
                  Colors.pink.withOpacity(0.3),
                ],
                onTap: () {
                  // Navigate to the Edit Profile screen
                },
              ),
              const SizedBox(height: 16),
              ActionCard(
                icon: Icons.lock,
                title: 'Change Password',
                subtitle: 'Update your account password',
                iconContainerGradient: [
                  Colors.blue.withOpacity(0.3),
                  Colors.cyan.withOpacity(0.3),
                ],
                onTap: () {
                  // Navigate to the Change Password screen
                },
              ),
              const SizedBox(height: 32),

              // App Preferences Section
              const Text(
                'App Preferences',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ActionCard(
                icon: Icons.notifications,
                title: 'Notifications',
                subtitle: 'Manage your alerts and sounds',
                iconContainerGradient: [
                  Colors.green.withOpacity(0.3),
                  Colors.teal.withOpacity(0.3),
                ],
                onTap: () {
                  // Navigate to Notifications settings
                },
              ),
              const SizedBox(height: 16),
              ActionCard(
                icon: Icons.dark_mode,
                title: 'Theme',
                subtitle: 'Switch between light and dark mode',
                iconContainerGradient: [
                  Colors.deepOrange.withOpacity(0.3),
                  Colors.amber.withOpacity(0.3),
                ],
                onTap: () {
                  // Implement theme change logic
                },
              ),
              const SizedBox(height: 32),

              // Legal Section
              const Text(
                'Legal',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ActionCard(
                icon: Icons.policy,
                title: 'Privacy Policy',
                subtitle: 'Read our privacy policy',
                iconContainerGradient: [
                  Colors.grey.withOpacity(0.3),
                  Colors.blueGrey.withOpacity(0.3),
                ],
                onTap: () {
                  // Navigate to Privacy Policy screen/link
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
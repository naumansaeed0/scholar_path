// lib/widgets/app_logo.dart

import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final String assetPath; // Make path configurable

  const AppLogo({
    super.key,
    this.size = 100,
    this.assetPath = 'assets/logo.png', // Default path
  });

  @override
  Widget build(BuildContext context) {
    // Consider adding error handling for missing asset
    try {
      return Image.asset(
        assetPath,
        height: size,
        width: size,
        errorBuilder: (context, error, stackTrace) {
          // Show a placeholder if the logo fails to load
          print("⚠️ Error loading logo asset: $assetPath - $error");
          return Icon(Icons.school, size: size, color: Theme.of(context).colorScheme.primary);
        },
      );
    } catch (e) {
      print("⚠️ Exception loading logo asset: $assetPath - $e");
      return Icon(Icons.school, size: size, color: Theme.of(context).colorScheme.primary);
    }
  }
}



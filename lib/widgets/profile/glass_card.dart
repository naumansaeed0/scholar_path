import 'package:flutter/material.dart';
import 'dart:ui'; // Required for ImageFilter

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double sigmaX;
  final double sigmaY;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24.0), // Default padding
    this.borderRadius = 20.0, // Default border radius
    this.sigmaX = 15.0, // Default sigmaX for blur
    this.sigmaY = 15.0, // Default sigmaY for blur
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect( // Important for BackdropFilter to respect border radius
      borderRadius: BorderRadius.circular(this.borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: this.sigmaX, sigmaY: this.sigmaY),
        child: Container(
          width: double.infinity,
          padding: this.padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(this.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.05),
              ],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: child
        ),
      ),
    );
  }
}
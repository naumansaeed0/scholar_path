// lib/flows/student/widgets/loading_indicator.dart

import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth; // Make stroke width configurable

  const LoadingIndicator({
    super.key,
    this.size = 40.0, // Slightly smaller default
    this.color,
    this.strokeWidth = 3.0, // Slightly thinner default
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          // Use provided color or theme's primary color
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
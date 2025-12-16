// lib/core/responsive.dart

import 'package:flutter/material.dart';

// Defines the screen size breakpoints.
// These should match the breakpoints in your ResponsiveLayout widget.
class ResponsiveBreakpoints {
  static const int mobile = 600;
  static const int tablet = 1200;
}

class Responsive {
  const Responsive._(); // Private constructor

  /// A convenience method to quickly check if the screen is mobile.
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < ResponsiveBreakpoints.mobile;

  /// A convenience method to quickly check if the screen is a tablet.
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= ResponsiveBreakpoints.mobile &&
          MediaQuery.of(context).size.width < ResponsiveBreakpoints.tablet;

  /// A convenience method to quickly check if the screen is desktop.
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= ResponsiveBreakpoints.tablet;

  /// Calculates the number of columns for a grid based on screen width.
  static int columnsForWidth(double width, {int min = 1, int max = 4}) {
    if (width >= ResponsiveBreakpoints.tablet) return max; // Wide screen
    if (width >= ResponsiveBreakpoints.mobile) {
      // Tablet screen
      return (max - 1).clamp(min, max);
    }
    return min; // Narrow (mobile) screen
  }
}



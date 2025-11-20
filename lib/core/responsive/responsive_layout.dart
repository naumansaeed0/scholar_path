// lib/core/responsive/responsive_layout.dart

import 'package:flutter/material.dart';

/// Defines the screen size breakpoints.
class ResponsiveBreakpoints {
  static const int mobile = 600;
  static const int tablet = 1200;
// Anything above 1200 is considered desktop
}

/// A layout widget that provides different widgets based on the screen size.
///
/// This is the core solution to your responsiveness issues.
/// You provide three distinct layouts, and this widget handles
/// showing the correct one.
class ResponsiveLayout extends StatelessWidget {
  /// The layout to display for mobile screens
  /// (width < 600)
  final Widget mobile;

  /// The layout to display for tablet screens
  /// (600 <= width < 1200)
  final Widget tablet;

  /// The layout to display for desktop/web screens
  /// (width >= 1200)
  final Widget desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    required this.tablet,
    required this.desktop,
  });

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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // We use constraints.maxWidth to determine the screen size.

        if (constraints.maxWidth >= ResponsiveBreakpoints.tablet) {
          // If the width is greater than or equal to the tablet breakpoint,
          // show the desktop layout.
          return desktop;
        } else if (constraints.maxWidth >= ResponsiveBreakpoints.mobile) {
          // If the width is greater than or equal to the mobile breakpoint,
          // show the tablet layout.
          return tablet;
        } else {
          // Otherwise, show the mobile layout.
          return mobile;
        }
      },
    );
  }
}
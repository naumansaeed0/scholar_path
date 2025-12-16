// lib/widgets/custom_button.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final bool isSecondary;
  final IconData? leadingIcon; // Optional icon

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
    this.isSecondary = false,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Determine colors based on button type
    final primaryColor = colorScheme.primary;
    final onPrimaryColor = colorScheme.onPrimary;
    final secondaryForegroundColor = colorScheme.primary; // Text/Icon color for secondary

    final buttonStyle = isSecondary
        ? theme.outlinedButtonTheme.style?.copyWith(
      // Ensure consistent height from ElevatedButton theme
      minimumSize: MaterialStateProperty.resolveWith(
            (states) => Size(
          fullWidth ? double.infinity : 0,
          theme.elevatedButtonTheme.style?.minimumSize
              ?.resolve(states)
              ?.height ??
              AppConstants.buttonHeight,
        ),
      ),
      padding: MaterialStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14)
      ),
    )
        : theme.elevatedButtonTheme.style?.copyWith(
      minimumSize: MaterialStateProperty.resolveWith(
            (states) => Size(
          fullWidth ? double.infinity : 0,
          theme.elevatedButtonTheme.style?.minimumSize?.resolve(states)?.height ?? AppConstants.buttonHeight,
        ),
      ),
      padding: MaterialStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14)
      ),
    );

    final textColor = isSecondary ? secondaryForegroundColor : onPrimaryColor;
    final loadingIndicatorColor = isSecondary ? secondaryForegroundColor : onPrimaryColor;

    Widget label = Text(
      text,
      // Use labelLarge from theme, override color
      style: textTheme.labelLarge?.copyWith(color: textColor),
    );

    if (leadingIcon != null && !isLoading) {
      label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(leadingIcon, size: 18, color: textColor), // Adjust size as needed
          const SizedBox(width: 8),
          label,
        ],
      );
    }

    final child = isLoading
        ? SizedBox(
      width: 20, // Smaller indicator
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: loadingIndicatorColor,
      ),
    )
        : label;

    final button = isSecondary
        ? OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: buttonStyle,
      child: child,
    )
        : ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: buttonStyle,
      child: child,
    );

    // If not full width, don't wrap in SizedBox
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}



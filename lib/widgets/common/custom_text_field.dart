// lib/widgets/custom_text_field.dart

import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool isPassword;
  final IconData? icon;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final int maxLines;
  final void Function(String)? onChanged;
  final bool enabled;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.isPassword = false,
    this.icon,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.maxLines = 1,
    this.onChanged,
    this.enabled = true,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeDecorationDefaults = theme.inputDecorationTheme;
    final colorScheme = theme.colorScheme;

    // --- THIS IS THE FIX ---
    // If maxLines is > 1, force keyboardType to multiline,
    // and ensure textInputAction is newline or null.
    final bool isMultiline = widget.maxLines > 1;
    final TextInputType effectiveKeyboardType =
    isMultiline ? TextInputType.multiline : widget.keyboardType;
    final TextInputAction? effectiveTextInputAction =
    isMultiline ? TextInputAction.newline : widget.textInputAction;
    // -----------------------

    final effectiveDecoration = InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      prefixIcon: widget.icon != null
          ? Icon(
        widget.icon,
        color: themeDecorationDefaults.prefixIconColor ??
            colorScheme.onSurfaceVariant,
      )
          : null,
      suffixIcon: widget.isPassword
          ? IconButton(
        icon: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          color: themeDecorationDefaults.suffixIconColor ??
              colorScheme.onSurfaceVariant,
        ),
        onPressed: () {
          setState(() => _obscureText = !_obscureText);
        },
      )
          : null,
      filled: themeDecorationDefaults.filled,
      fillColor: widget.enabled
          ? themeDecorationDefaults.fillColor
          : theme.disabledColor.withOpacity(0.04),
      border: themeDecorationDefaults.border,
      enabledBorder: themeDecorationDefaults.enabledBorder,
      focusedBorder: themeDecorationDefaults.focusedBorder,
      errorBorder: themeDecorationDefaults.errorBorder,
      focusedErrorBorder: themeDecorationDefaults.focusedErrorBorder,
      disabledBorder: themeDecorationDefaults.disabledBorder,
      labelStyle: themeDecorationDefaults.labelStyle,
      hintStyle: themeDecorationDefaults.hintStyle,
      errorStyle: themeDecorationDefaults.errorStyle,
      helperStyle: themeDecorationDefaults.helperStyle,
      prefixStyle: themeDecorationDefaults.prefixStyle,
      suffixStyle: themeDecorationDefaults.suffixStyle,
      counterStyle: themeDecorationDefaults.counterStyle,
      contentPadding: themeDecorationDefaults.contentPadding,
      isDense: themeDecorationDefaults.isDense,
    );

    return TextFormField(
      controller: widget.controller,
      obscureText: _obscureText,
      keyboardType: effectiveKeyboardType, // Use effective type
      textInputAction: effectiveTextInputAction, // Use effective action
      validator: widget.validator,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      enabled: widget.enabled,
      decoration: effectiveDecoration,
    );
  }
}



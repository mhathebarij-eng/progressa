import 'package:flutter/material.dart';

/// Standardized text input field that respects the app theme
///
/// This widget ensures consistent styling across all text inputs in the app.
/// It automatically uses the InputDecorationTheme defined in app_theme.dart.
///
/// Usage:
/// ```dart
/// AppTextField(
///   hint: 'Enter email',
///   prefixIcon: Icons.email,
///   controller: emailController,
///   validator: Validators.email,
/// )
/// ```
class BaseTextField extends StatelessWidget {
  final String? hint;
  final String? label;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? suffixText;
  final TextEditingController? controller;
  final bool obscureText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final bool enabled;
  final String? initialValue;
  final FocusNode? focusNode;
  final bool readOnly;
  final int? maxLength;
  final TextInputAction? textInputAction;
  final TextAlign textAlign;
  final VoidCallback? onTap;

  const BaseTextField({
    super.key,
    this.hint,
    this.label,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixText,
    this.controller,
    this.obscureText = false,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.initialValue,
    this.focusNode,
    this.readOnly = false,
    this.maxLength,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      minLines: minLines,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      enabled: enabled,
      initialValue: initialValue,
      focusNode: focusNode,
      readOnly: readOnly,
      maxLength: maxLength,
      textInputAction: textInputAction,
      textAlign: textAlign,
      onTap: onTap,
      decoration: InputDecoration(
        hintText: hint,
        labelText: label,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
        suffixIcon: suffixIcon,
        suffixText: suffixText,
        // All other decoration properties come from theme
      ),
    );
  }
}

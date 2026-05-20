import 'package:flutter/material.dart';

/// Standardized dropdown field that respects the app theme
///
/// This widget ensures consistent styling across all dropdowns in the app.
/// It automatically uses the InputDecorationTheme defined in app_theme.dart.
///
/// Usage:
/// ```dart
/// AppDropdown<String>(
///   label: 'Select Role',
///   value: selectedRole,
///   items: roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
///   onChanged: (value) => setState(() => selectedRole = value),
/// )
/// ```
class BaseDropdown<T> extends StatelessWidget {
  final String? hint;
  final String? label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;
  final bool enabled;
  final IconData? prefixIcon;

  const BaseDropdown({
    super.key,
    this.hint,
    this.label,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        labelText: label,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
        // All other decoration properties come from theme
      ),
    );
  }
}

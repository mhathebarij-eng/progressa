import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/storage/local_store.dart';
import 'package:progressa/core/theme/app_theme.dart';

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

/// Memoized light theme data provider
final lightThemeProvider = Provider<ThemeData>((ref) {
  return AppTheme.getTheme(
    Brightness.light,
    'fr',
    seedColor: AppTheme.primaryColor,
  );
});

/// Memoized dark theme data provider
final darkThemeProvider = Provider<ThemeData>((ref) {
  return AppTheme.getTheme(
    Brightness.dark,
    'fr',
    seedColor: AppTheme.primaryColor,
    useDarkAccent: false,
  );
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  static const String _themeKey = 'theme_mode';

  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  void _loadTheme() {
    final savedTheme = LocalStore.getData(_themeKey);
    if (savedTheme != null) {
      state = ThemeMode.values.firstWhere(
        (e) => e.toString() == savedTheme,
        orElse: () => ThemeMode.system,
      );
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await LocalStore.saveData(_themeKey, mode.toString());
  }

  Future<void> toggleTheme() async {
    if (state == ThemeMode.dark) {
      await setThemeMode(ThemeMode.light);
    } else {
      await setThemeMode(ThemeMode.dark);
    }
  }
}

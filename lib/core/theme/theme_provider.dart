import 'package:kids_cartoon_hub/ui/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'parent_theme.dart';
import 'kids_theme.dart';

enum AppThemeMode { parent, kids }

class ThemeNotifier extends StateNotifier<AppThemeMode> {
  ThemeNotifier() : super(AppThemeMode.parent);

  void setParentMode() {
    state = AppThemeMode.parent;
  }

  void setKidsMode() {
    state = AppThemeMode.kids;
  }

  void toggleTheme() {
    state = state == AppThemeMode.parent ? AppThemeMode.kids : AppThemeMode.parent;
  }
}

final themeNotifierProvider = StateNotifierProvider<ThemeNotifier, AppThemeMode>((ref) {
  return ThemeNotifier();
});

final currentThemeProvider = Provider<ThemeData>((ref) {
  final mode = ref.watch(themeNotifierProvider);
  switch (mode) {
    case AppThemeMode.parent:
      return ParentTheme.themeData;
    case AppThemeMode.kids:
      return KidsTheme.themeData;
  }
});


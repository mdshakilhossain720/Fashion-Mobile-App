import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/shared_prefs_provider.dart';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final saved = ref.read(sharedPrefsProvider).getString(PrefKeys.themeMode);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.light,
    );
  }

  void setMode(ThemeMode mode) {
    state = mode;
    ref.read(sharedPrefsProvider).setString(PrefKeys.themeMode, mode.name);
  }

  /// Flips between light and dark, resolving `system` against [platform].
  void toggle(Brightness platform) {
    final isDark =
        state == ThemeMode.dark ||
        (state == ThemeMode.system && platform == Brightness.dark);
    setMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }
}

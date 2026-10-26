import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_spacing.dart';
import '../../app/theme/theme_mode_provider.dart';
import '../utils/context_ext.dart';

/// Animated sun/moon toggle. Use [asSwitch] inside settings lists.
class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key, this.asSwitch = false});

  final bool asSwitch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(themeModeProvider);
    final isDark = context.isDark;
    void toggle() => ref
        .read(themeModeProvider.notifier)
        .toggle(MediaQuery.platformBrightnessOf(context));

    if (asSwitch) {
      return Switch(value: isDark, onChanged: (_) => toggle());
    }

    return IconButton(
      tooltip: isDark ? 'Light mode' : 'Dark mode',
      onPressed: toggle,
      icon: AnimatedSwitcher(
        duration: AppDurations.medium,
        transitionBuilder: (child, anim) => RotationTransition(
          turns: Tween(begin: 0.75, end: 1.0).animate(anim),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Icon(
          isDark ? LucideIcons.sun : LucideIcons.moon,
          key: ValueKey(isDark),
          size: 21,
        ),
      ),
    );
  }
}

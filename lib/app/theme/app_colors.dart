import 'package:flutter/material.dart';

/// Raw brand palette. Widgets should prefer [NovaColors] via
/// `context.colors` so light/dark variants resolve automatically.
abstract final class AppColors {
  static const primary = Color(0xFF171717);
  static const accent = Color(0xFFC6A77D);
  static const accentDeep = Color(0xFFA9875B);

  static const backgroundLight = Color(0xFFFFFFFF);
  static const surfaceLight = Color(0xFFF7F6F3);
  static const borderLight = Color(0xFFECE9E3);
  static const textPrimaryLight = Color(0xFF171717);
  static const textSecondaryLight = Color(0xFF7B7975);

  static const backgroundDark = Color(0xFF121212);
  static const surfaceDark = Color(0xFF1E1E1E);
  static const borderDark = Color(0xFF2C2C2C);
  static const textPrimaryDark = Color(0xFFF4F2EE);
  static const textSecondaryDark = Color(0xFF9C9A96);

  static const sale = Color(0xFFB5462F);
  static const success = Color(0xFF3E7C57);
  static const warning = Color(0xFFD08A2C);
  static const info = Color(0xFF41709B);
  static const star = Color(0xFFE2A72E);
}

/// Theme-aware design tokens exposed as a [ThemeExtension].
@immutable
class NovaColors extends ThemeExtension<NovaColors> {
  const NovaColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.sale,
    required this.success,
    required this.star,
    required this.shadow,
    required this.inverse,
    required this.onInverse,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color sale;
  final Color success;
  final Color star;
  final Color shadow;

  /// High-contrast fill (black in light mode, off-white in dark mode).
  final Color inverse;
  final Color onInverse;

  static const light = NovaColors(
    background: AppColors.backgroundLight,
    surface: AppColors.surfaceLight,
    surfaceElevated: Colors.white,
    border: AppColors.borderLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    accent: AppColors.accent,
    sale: AppColors.sale,
    success: AppColors.success,
    star: AppColors.star,
    shadow: Color(0x14000000),
    inverse: AppColors.primary,
    onInverse: Colors.white,
  );

  static const dark = NovaColors(
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    surfaceElevated: Color(0xFF242424),
    border: AppColors.borderDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    accent: AppColors.accent,
    sale: Color(0xFFD9674F),
    success: Color(0xFF5DA57A),
    star: AppColors.star,
    shadow: Color(0x33000000),
    inverse: AppColors.textPrimaryDark,
    onInverse: AppColors.primary,
  );

  @override
  NovaColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? sale,
    Color? success,
    Color? star,
    Color? shadow,
    Color? inverse,
    Color? onInverse,
  }) {
    return NovaColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      sale: sale ?? this.sale,
      success: success ?? this.success,
      star: star ?? this.star,
      shadow: shadow ?? this.shadow,
      inverse: inverse ?? this.inverse,
      onInverse: onInverse ?? this.onInverse,
    );
  }

  @override
  NovaColors lerp(NovaColors? other, double t) {
    if (other == null) return this;
    return NovaColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      sale: Color.lerp(sale, other.sale, t)!,
      success: Color.lerp(success, other.success, t)!,
      star: Color.lerp(star, other.star, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      inverse: Color.lerp(inverse, other.inverse, t)!,
      onInverse: Color.lerp(onInverse, other.onInverse, t)!,
    );
  }
}

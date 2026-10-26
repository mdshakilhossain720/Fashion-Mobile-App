import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  /// Display face used for the logo and editorial headings.
  static TextStyle display(TextStyle? base) =>
      GoogleFonts.playfairDisplay(textStyle: base);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final nova = isDark ? NovaColors.dark : NovaColors.light;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: nova.inverse,
      onPrimary: nova.onInverse,
      secondary: AppColors.accent,
      onSecondary: AppColors.primary,
      tertiary: AppColors.accentDeep,
      onTertiary: Colors.white,
      error: nova.sale,
      onError: Colors.white,
      surface: nova.background,
      onSurface: nova.textPrimary,
      onSurfaceVariant: nova.textSecondary,
      surfaceContainerLowest: nova.background,
      surfaceContainerLow: nova.surface,
      surfaceContainer: nova.surface,
      surfaceContainerHigh: nova.surfaceElevated,
      surfaceContainerHighest: nova.surfaceElevated,
      outline: nova.border,
      outlineVariant: nova.border,
      shadow: Colors.black,
      inverseSurface: nova.inverse,
      onInverseSurface: nova.onInverse,
    );

    final baseText = GoogleFonts.dmSansTextTheme(
      // ThemeData(brightness: brightness).textTheme,
    ).apply(bodyColor: nova.textPrimary, displayColor: nova.textPrimary);

    final textTheme = baseText.copyWith(
      displaySmall: display(baseText.displaySmall).copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.15,
        color: nova.textPrimary,
      ),
      headlineMedium: display(baseText.headlineMedium).copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: nova.textPrimary,
      ),
      headlineSmall: display(baseText.headlineSmall).copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: nova.textPrimary,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(fontSize: 15, height: 1.5),
      bodyMedium: baseText.bodyMedium?.copyWith(fontSize: 13.5, height: 1.45),
      bodySmall: baseText.bodySmall?.copyWith(
        fontSize: 12,
        height: 1.4,
        color: nova.textSecondary,
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelMedium: baseText.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      labelSmall: baseText.labelSmall?.copyWith(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );

    final fieldBorder = OutlineInputBorder(
      borderRadius: AppRadius.field,
      borderSide: BorderSide(color: nova.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: nova.background,
      canvasColor: nova.background,
      // textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      extensions: [nova],
      dividerTheme: DividerThemeData(
        color: nova.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: nova.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: nova.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: nova.shadow,
        centerTitle: true,
        titleTextStyle: textTheme.titleMedium?.copyWith(fontSize: 16),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: nova.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: nova.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: nova.textSecondary),
        labelStyle: textTheme.bodyMedium?.copyWith(color: nova.textSecondary),
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(
          color: nova.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: nova.textSecondary,
        suffixIconColor: nova.textSecondary,
        border: fieldBorder,
        enabledBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: nova.textPrimary, width: 1.2),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: nova.sale),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: nova.sale, width: 1.2),
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: nova.sale),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: nova.inverse,
          foregroundColor: nova.onInverse,
          disabledBackgroundColor: nova.border,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.field),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: nova.textPrimary,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: nova.textPrimary.withValues(alpha: 0.85)),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.field),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: nova.textPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: nova.textPrimary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: nova.surface,
        selectedColor: nova.inverse,
        disabledColor: nova.surface,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.chip),
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: nova.onInverse,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        showCheckmark: false,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: nova.inverse,
        inactiveTrackColor: nova.border,
        thumbColor: nova.inverse,
        overlayColor: nova.inverse.withValues(alpha: 0.08),
        trackHeight: 3,
        rangeThumbShape: const RoundRangeSliderThumbShape(
          enabledThumbRadius: 9,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? nova.onInverse
              : nova.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? nova.inverse : nova.surface,
        ),
        trackOutlineColor: WidgetStateProperty.all(nova.border),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? nova.inverse : null,
        ),
        checkColor: WidgetStateProperty.all(nova.onInverse),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? nova.inverse
              : nova.textSecondary,
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: AppColors.accent,
        textColor: AppColors.primary,
        textStyle: textTheme.labelSmall?.copyWith(
          fontSize: 9.5,
          letterSpacing: 0,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: nova.inverse,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: nova.onInverse),
        actionTextColor: AppColors.accent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.field),
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: nova.background,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: nova.border,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: nova.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardLarge),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: nova.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: nova.shadow,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.field),
        textStyle: textTheme.bodyMedium,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: nova.inverse,
        linearTrackColor: nova.border,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: nova.textPrimary,
        unselectedLabelColor: nova.textSecondary,
        indicatorColor: nova.textPrimary,
        labelStyle: textTheme.titleSmall,
        unselectedLabelStyle: textTheme.titleSmall,
        dividerColor: nova.border,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: nova.textPrimary,
        collapsedIconColor: nova.textSecondary,
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: nova.textPrimary,
        textColor: nova.textPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}

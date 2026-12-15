import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Builds the light and dark themes. Plus Jakarta Sans for Latin text, with
/// Hind Siliguri as the fallback so Bangla glyphs render in a matching style.
abstract final class AppTheme {
  static const String latinFont = 'PlusJakartaSans';
  static const List<String> fallbackFonts = ['HindSiliguri'];

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;
    const space = AppSpacing.regular;

    final scheme =
        ColorScheme.fromSeed(
          seedColor: BrandPalette.teal,
          brightness: brightness,
        ).copyWith(
          primary: isDark ? const Color(0xFF38C6E6) : BrandPalette.teal,
          onPrimary: isDark ? BrandPalette.ink : Colors.white,
          primaryContainer: isDark
              ? const Color(0xFF103844)
              : BrandPalette.tealSoft,
          onPrimaryContainer: isDark ? BrandPalette.tealSoft : BrandPalette.ink,
          error: BrandPalette.coral,
          surface: colors.backdrop,
          onSurface: isDark ? const Color(0xFFE8F1F5) : BrandPalette.ink,
          outline: colors.glassBorder,
          outlineVariant: colors.glassBorder,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: latinFont,
      fontFamilyFallback: fallbackFonts,
      scaffoldBackgroundColor: colors.backdrop,
      extensions: [colors, space],
    );

    final text = base.textTheme
        .apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
          fontFamily: latinFont,
          fontFamilyFallback: fallbackFonts,
        )
        .copyWith(
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: scheme.onSurface,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.3,
            color: scheme.onSurface,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            height: 1.5,
            color: scheme.onSurface,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        );

    return base.copyWith(
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        padding: EdgeInsets.symmetric(horizontal: space.sm, vertical: space.xs),
        shape: StadiumBorder(
          side: BorderSide(
            color: isDark ? colors.glassBorder : const Color(0xFF8A96A3),
          ),
        ),
        backgroundColor: colors.glassFill,
        selectedColor: scheme.primary,
        secondaryLabelStyle: text.labelLarge?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.snackBg,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.snackFg,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: colors.snackAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(space.radiusMd),
        ),
        insetPadding: EdgeInsets.all(space.lg),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(
            horizontal: space.xxl,
            vertical: space.md,
          ),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge?.copyWith(fontSize: 15),
          padding: EdgeInsets.symmetric(horizontal: space.sm),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        elevation: 0,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? scheme.onPrimary
              : colors.mutedText,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? scheme.primary
              : colors.switchTrackOff,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? scheme.primary
              : colors.mutedText.withValues(alpha: 0.5),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}

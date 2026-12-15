import 'package:material_ui/material_ui.dart';

/// Brand palette from the brief: #0891B2 #E6F6FA #0F2530 #E5484D.
abstract final class BrandPalette {
  static const Color teal = Color(0xFF0891B2);
  static const Color tealSoft = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color coral = Color(0xFFE5484D);
  static const Color amber = Color(0xFFF5B54A);
}

/// Semantic colours that Material's [ColorScheme] has no slot for.
/// Widgets read these through `context.colors`, never as raw hex values.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.backdrop,
    required this.blobA,
    required this.blobB,
    required this.blobC,
    required this.glassFill,
    required this.glassFillStrong,
    required this.glassBorder,
    required this.cardShadow,
    required this.unreadAccent,
    required this.mutedText,
    required this.skeleton,
    required this.skeletonHighlight,
    required this.iconTileBg,
    required this.dangerSoft,
    required this.snackBg,
    required this.snackFg,
    required this.snackAction,
    required this.swipeRead,
    required this.swipeUnread,
    required this.sheetFill,
    required this.switchTrackOff,
  });

  final Color backdrop;
  final Color blobA;
  final Color blobB;
  final Color blobC;
  final Color glassFill;
  final Color glassFillStrong;
  final Color glassBorder;
  final Color cardShadow;
  final Color unreadAccent;
  final Color mutedText;
  final Color skeleton;
  final Color skeletonHighlight;
  final Color iconTileBg;
  final Color dangerSoft;
  final Color snackBg;
  final Color snackFg;
  final Color snackAction;
  final Color swipeRead;
  final Color swipeUnread;

  /// Bottom sheets need more opacity than cards so small text stays legible.
  final Color sheetFill;
  final Color switchTrackOff;

  static const AppColors light = AppColors(
    backdrop: Color(0xFFF4FAFC),
    blobA: Color(0xFF7DD3E8),
    blobB: Color(0xFFBDEBF5),
    blobC: Color(0xFFFFD9D0),
    glassFill: Color(0xB8FFFFFF),
    glassFillStrong: Color(0xE6FFFFFF),
    glassBorder: Color(0xFFDDE6EE),
    cardShadow: Color(0x1A0F2530),
    unreadAccent: BrandPalette.teal,
    mutedText: Color(0xFF6B7A86),
    skeleton: Color(0xFFE1E6EF),
    skeletonHighlight: Color(0xFFF3F6FA),
    iconTileBg: BrandPalette.tealSoft,
    dangerSoft: Color(0xFFFBE7E6),
    snackBg: Color(0xFF1C2433),
    snackFg: Color(0xFFFFFFFF),
    snackAction: BrandPalette.amber,
    swipeRead: BrandPalette.teal,
    swipeUnread: Color(0xFF5B6B79),
    sheetFill: Color(0xF2FFFFFF),
    switchTrackOff: Color(0xFFD5DEE6),
  );

  static const AppColors dark = AppColors(
    backdrop: Color(0xFF07161C),
    blobA: Color(0xFF0B5F75),
    blobB: Color(0xFF0E3A4A),
    blobC: Color(0xFF5A2430),
    glassFill: Color(0x9E0F2A35),
    glassFillStrong: Color(0xD6123744),
    glassBorder: Color(0x29FFFFFF),
    cardShadow: Color(0x66000000),
    unreadAccent: Color(0xFF38C6E6),
    mutedText: Color(0xFF93A6B2),
    skeleton: Color(0xFF1C3340),
    skeletonHighlight: Color(0xFF284454),
    iconTileBg: Color(0xFF103844),
    dangerSoft: Color(0xFF3A1D22),
    snackBg: Color(0xFFE9F2F6),
    snackFg: BrandPalette.ink,
    snackAction: Color(0xFFB4730A),
    swipeRead: Color(0xFF0E7F9C),
    swipeUnread: Color(0xFF41525F),
    sheetFill: Color(0xF00B1D25),
    switchTrackOff: Color(0xFF2A3F4C),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      backdrop: l(backdrop, other.backdrop),
      blobA: l(blobA, other.blobA),
      blobB: l(blobB, other.blobB),
      blobC: l(blobC, other.blobC),
      glassFill: l(glassFill, other.glassFill),
      glassFillStrong: l(glassFillStrong, other.glassFillStrong),
      glassBorder: l(glassBorder, other.glassBorder),
      cardShadow: l(cardShadow, other.cardShadow),
      unreadAccent: l(unreadAccent, other.unreadAccent),
      mutedText: l(mutedText, other.mutedText),
      skeleton: l(skeleton, other.skeleton),
      skeletonHighlight: l(skeletonHighlight, other.skeletonHighlight),
      iconTileBg: l(iconTileBg, other.iconTileBg),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      snackBg: l(snackBg, other.snackBg),
      snackFg: l(snackFg, other.snackFg),
      snackAction: l(snackAction, other.snackAction),
      swipeRead: l(swipeRead, other.swipeRead),
      swipeUnread: l(swipeUnread, other.swipeUnread),
      sheetFill: l(sheetFill, other.sheetFill),
      switchTrackOff: l(switchTrackOff, other.switchTrackOff),
    );
  }
}

/// Spacing, radius and motion tokens. Every padding/gap in the UI comes from here.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xxs = 2,
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 20,
    this.xxl = 24,
    this.xxxl = 32,
    this.radiusSm = 10,
    this.radiusMd = 14,
    this.radiusLg = 18,
    this.radiusPill = 999,
    this.iconTile = 48,
    this.blur = 18,
    this.pressLift = 3,
    this.fast = const Duration(milliseconds: 150),
    this.medium = const Duration(milliseconds: 260),
    this.slow = const Duration(milliseconds: 420),
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusPill;
  final double iconTile;
  final double blur;
  final double pressLift;
  final Duration fast;
  final Duration medium;
  final Duration slow;

  static const AppSpacing regular = AppSpacing();

  @override
  AppSpacing copyWith() => this;

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) => this;
}

extension ThemeTokens on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get scheme => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  AppSpacing get space => Theme.of(this).extension<AppSpacing>()!;
}

import 'package:flutter/material.dart';

/// PrimeReact Aura colour tokens, emerald primary: [dark] on slate surfaces, [light] on gray surfaces.
/// Widgets read the active palette with `context.colors`; the themes carry it as a [ThemeExtension].
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.primary,
    required this.primaryHover,
    required this.primaryActive,
    required this.primaryContrast,
    required this.background,
    required this.surface,
    required this.surfaceHover,
    required this.border,
    required this.fieldBackground,
    required this.fieldBorder,
    required this.text,
    required this.textMuted,
    required this.placeholder,
    required this.highlight,
    required this.highlightText,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.slate,
    required this.slateStrong,
    required this.sky,
    required this.orange,
    required this.violet,
    required this.pink,
    required this.yellow,
  });

  static const dark = AppColors(
    brightness: Brightness.dark,
    primary: Color(0xFF34D399),
    primaryHover: Color(0xFF6EE7B7),
    primaryActive: Color(0xFFA7F3D0),
    primaryContrast: Color(0xFF0F172A),
    background: Color(0xFF020617),
    surface: Color(0xFF0F172A),
    surfaceHover: Color(0xFF1E293B),
    border: Color(0xFF334155),
    fieldBackground: Color(0xFF020617),
    fieldBorder: Color(0xFF475569),
    text: Color(0xFFFFFFFF),
    textMuted: Color(0xFF94A3B8),
    placeholder: Color(0xFF64748B),
    highlight: Color(0x2934D399),
    highlightText: Color(0xDEFFFFFF),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFB923C),
    danger: Color(0xFFF87171),
    info: Color(0xFF38BDF8),
    slate: Color(0xFFCBD5E1),
    slateStrong: Color(0xFF475569),
    sky: Color(0xFF38BDF8),
    orange: Color(0xFFFB923C),
    violet: Color(0xFFA78BFA),
    pink: Color(0xFFF472B6),
    yellow: Color(0xFFFACC15),
  );

  static const light = AppColors(
    brightness: Brightness.light,
    primary: Color(0xFF10B981),
    primaryHover: Color(0xFF059669),
    primaryActive: Color(0xFF047857),
    primaryContrast: Color(0xFFFFFFFF),
    background: Color(0xFFF3F4F6),
    surface: Color(0xFFFFFFFF),
    surfaceHover: Color(0xFFF3F4F6),
    border: Color(0xFFE5E7EB),
    fieldBackground: Color(0xFFFFFFFF),
    fieldBorder: Color(0xFFD1D5DB),
    text: Color(0xFF374151),
    textMuted: Color(0xFF6B7280),
    placeholder: Color(0xFF9CA3AF),
    highlight: Color(0xFFECFDF5),
    highlightText: Color(0xFF047857),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF97316),
    danger: Color(0xFFEF4444),
    info: Color(0xFF0EA5E9),
    slate: Color(0xFF4B5563),
    slateStrong: Color(0xFF9CA3AF),
    sky: Color(0xFF0EA5E9),
    orange: Color(0xFFF97316),
    violet: Color(0xFF8B5CF6),
    pink: Color(0xFFEC4899),
    yellow: Color(0xFFEAB308),
  );

  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>()!;

  final Brightness brightness;
  final Color primary;
  final Color primaryHover;
  final Color primaryActive;
  final Color primaryContrast;
  final Color background;
  final Color surface;
  final Color surfaceHover;
  final Color border;
  final Color fieldBackground;
  final Color fieldBorder;
  final Color text;
  final Color textMuted;
  final Color placeholder;
  final Color highlight;
  final Color highlightText;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;
  final Color slate;
  final Color slateStrong;
  final Color sky;
  final Color orange;
  final Color violet;
  final Color pink;
  final Color yellow;

  Color get focusBorder => primary;

  @override
  AppColors copyWith() => this;

  /// Palettes switch at once, no colour blending.
  @override
  AppColors lerp(AppColors? other, double t) => t < 0.5 || other == null ? this : other;
}

extension AppColorsX on BuildContext {
  AppColors get colors => AppColors.of(this);
}

abstract final class AppRadius {
  static const double checkbox = 4;
  static const double field = 6;
  static const double card = 12;
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

abstract final class AppFontSize {
  static const double xs = 12;
  static const double base = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

abstract final class Breakpoints {
  static const double sm = 640;
  static const double md = 768;
  static const double lg = 1024;
  static const double xl = 1280;
}

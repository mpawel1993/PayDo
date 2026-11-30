import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

const appFontFamily = 'Inter';

/// Light status/navigation bar icons on the dark palette, dark icons on the light one.
SystemUiOverlayStyle systemOverlayStyle(AppColors c) =>
    (c.brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: c.background,
    );

const _buttonPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);
const _buttonText = TextStyle(fontFamily: appFontFamily, fontSize: AppFontSize.base, fontWeight: FontWeight.w500);
final _fieldShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.field));
final _cardShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card));

OutlineInputBorder _fieldBorder(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(AppRadius.field),
  borderSide: BorderSide(color: color),
);

ButtonStyle textButtonSeverity(Color c) => ButtonStyle(
  foregroundColor: WidgetStatePropertyAll(c),
  overlayColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.pressed)
        ? c.withValues(alpha: 0.16)
        : states.contains(WidgetState.hovered)
        ? c.withValues(alpha: 0.04)
        : Colors.transparent,
  ),
);

ThemeData buildAppTheme([AppColors c = AppColors.dark]) {
  final colorScheme = ColorScheme(
    brightness: c.brightness,
    primary: c.primary,
    onPrimary: c.primaryContrast,
    secondary: c.primary,
    onSecondary: c.primaryContrast,
    surface: c.surface,
    onSurface: c.text,
    error: c.danger,
    onError: c.primaryContrast,
    outline: c.border,
  );
  final smallText = TextStyle(fontFamily: appFontFamily, fontSize: AppFontSize.xs, color: c.text);

  return ThemeData(
    useMaterial3: true,
    brightness: c.brightness,
    extensions: [c],
    fontFamily: appFontFamily,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: c.background,
    canvasColor: c.background,
    splashFactory: NoSplash.splashFactory,
    textTheme: (c.brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light()).textTheme.apply(
      fontFamily: appFontFamily,
      bodyColor: c.text,
      displayColor: c.text,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.primary,
      selectionHandleColor: c.primary,
      selectionColor: c.primary.withValues(alpha: 0.3),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.fieldBackground,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: _fieldBorder(c.fieldBorder),
      enabledBorder: _fieldBorder(c.fieldBorder),
      focusedBorder: _fieldBorder(c.focusBorder),
      errorBorder: _fieldBorder(c.danger),
      focusedErrorBorder: _fieldBorder(c.danger),
      hintStyle: TextStyle(color: c.placeholder, fontSize: AppFontSize.base),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? c.primary.withValues(alpha: 0.6)
              : states.contains(WidgetState.pressed)
              ? c.primaryActive
              : states.contains(WidgetState.hovered)
              ? c.primaryHover
              : c.primary,
        ),
        foregroundColor: WidgetStatePropertyAll(c.primaryContrast),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(_buttonPadding),
        minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
        shape: WidgetStatePropertyAll(_fieldShape),
        textStyle: const WidgetStatePropertyAll(_buttonText),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: textButtonSeverity(c.primary).copyWith(
        padding: const WidgetStatePropertyAll(_buttonPadding),
        minimumSize: const WidgetStatePropertyAll(Size(40, 40)),
        shape: WidgetStatePropertyAll(_fieldShape),
        textStyle: const WidgetStatePropertyAll(_buttonText),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: _cardShape,
      headerBackgroundColor: c.surface,
      headerForegroundColor: c.text,
      dividerColor: c.border,
      weekdayStyle: TextStyle(fontFamily: appFontFamily, fontSize: AppFontSize.xs, color: c.textMuted),
      dayStyle: const TextStyle(fontFamily: appFontFamily, fontSize: AppFontSize.xs),
      dayForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.primaryContrast
            : states.contains(WidgetState.disabled)
            ? c.placeholder
            : c.text,
      ),
      dayBackgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.primary : Colors.transparent,
      ),
      dayOverlayColor: WidgetStatePropertyAll(c.primary.withValues(alpha: 0.16)),
      todayForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.primaryContrast : c.primary,
      ),
      todayBackgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.primary : Colors.transparent,
      ),
      todayBorder: BorderSide(color: c.primary),
      yearForegroundColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? c.primaryContrast : c.text),
      yearBackgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.primary : Colors.transparent,
      ),
      cancelButtonStyle: textButtonSeverity(c.textMuted),
      confirmButtonStyle: textButtonSeverity(c.primary),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: c.surface,
      shape: _cardShape,
      helpTextStyle: TextStyle(fontFamily: appFontFamily, fontSize: AppFontSize.xs, color: c.textMuted),
      hourMinuteShape: _fieldShape,
      hourMinuteColor: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.selected) ? c.highlight : c.surfaceHover),
      hourMinuteTextColor: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.selected) ? c.primary : c.text),
      dayPeriodShape: _fieldShape,
      dayPeriodBorderSide: BorderSide(color: c.border),
      dayPeriodColor: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.selected) ? c.highlight : Colors.transparent),
      dayPeriodTextColor: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.selected) ? c.primary : c.textMuted),
      dialBackgroundColor: c.surfaceHover,
      dialHandColor: c.primary,
      dialTextColor: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.selected) ? c.primaryContrast : c.text),
      entryModeIconColor: c.textMuted,
      cancelButtonStyle: textButtonSeverity(c.textMuted),
      confirmButtonStyle: textButtonSeverity(c.primary),
    ),
    dialogTheme: DialogThemeData(backgroundColor: c.surface, surfaceTintColor: Colors.transparent, shape: _cardShape),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.field),
            side: BorderSide(color: c.border),
          ),
        ),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.field),
            side: BorderSide(color: c.border),
          ),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surface,
      contentTextStyle: TextStyle(fontFamily: appFontFamily, fontSize: AppFontSize.base, color: c.text),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        side: BorderSide(color: c.border),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      textStyle: smallText,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary, linearTrackColor: c.border, circularTrackColor: c.border),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? c.primaryContrast : c.textMuted),
      trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? c.primary : c.fieldBorder),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? c.primary : c.fieldBorder),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surfaceHover,
      selectedColor: c.highlight,
      side: BorderSide(color: c.border),
      shape: _fieldShape,
      labelStyle: smallText,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card))),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: c.highlight,
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.field)),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: appFontFamily,
          fontSize: AppFontSize.xs,
          fontWeight: FontWeight.w500,
          color: states.contains(WidgetState.selected) ? c.primary : c.textMuted,
        ),
      ),
    ),
    listTileTheme: ListTileThemeData(
      textColor: c.text,
      iconColor: c.textMuted,
      selectedColor: c.text,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      shape: _fieldShape,
      titleTextStyle: TextStyle(fontFamily: appFontFamily, fontSize: AppFontSize.base, color: c.text),
    ),
  );
}

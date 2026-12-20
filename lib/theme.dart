import 'package:flutter/material.dart';

/// One ground, one ink, one accent. Surfaces are told apart by a small step
/// in tone, never by a border or a shadow. Corners are square-ish everywhere.
class AppTheme {
  static const radius = BorderRadius.all(Radius.circular(6));

  static final light = _build(const ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0F6B5C),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF0F6B5C),
    onSecondary: Color(0xFFFFFFFF),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFF3F5F4), // ground
    onSurface: Color(0xFF14201C), // ink
    onSurfaceVariant: Color(0xFF4A5853),
    surfaceContainerLow: Color(0xFFEAEEEC), // one tone step above the ground
    surfaceContainer: Color(0xFFE2E8E5),
    surfaceContainerHighest: Color(0xFFD6DEDA),
    outlineVariant: Color(0xFFD6DEDA),
  ));

  static final dark = _build(const ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF5CC4AE),
    onPrimary: Color(0xFF06231D),
    secondary: Color(0xFF5CC4AE),
    onSecondary: Color(0xFF06231D),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    surface: Color(0xFF101614),
    onSurface: Color(0xFFE8EEEB),
    onSurfaceVariant: Color(0xFFA9B6B1),
    surfaceContainerLow: Color(0xFF18211E),
    surfaceContainer: Color(0xFF202B27),
    surfaceContainerHighest: Color(0xFF2A3732),
    outlineVariant: Color(0xFF2A3732),
  ));

  static ThemeData _build(ColorScheme cs) {
    final base = ThemeData(useMaterial3: true, colorScheme: cs);
    final t = base.textTheme
        .apply(bodyColor: cs.onSurface, displayColor: cs.onSurface);
    const figures = [FontFeature.tabularFigures()];

    final text = t.copyWith(
      // The one very large size: figures and key results.
      displayMedium: t.displayMedium?.copyWith(
          fontSize: 72,
          fontWeight: FontWeight.w700,
          letterSpacing: -3,
          height: 0.95,
          fontFeatures: figures),
      headlineLarge: t.headlineLarge?.copyWith(
          fontSize: 40,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.4,
          height: 1.05),
      titleLarge: t.titleLarge?.copyWith(
          fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.6),
      titleMedium: t.titleMedium?.copyWith(
          fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.2),
      bodyLarge: t.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: t.bodyMedium?.copyWith(
          fontSize: 15, height: 1.45, color: cs.onSurfaceVariant),
      labelLarge: t.labelLarge
          ?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
    );

    const shape = RoundedRectangleBorder(borderRadius: radius);
    const buttonSize = Size(0, 52);

    return base.copyWith(
      scaffoldBackgroundColor: cs.surface,
      textTheme: text,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: cs.surface,
        elevation: 0,
        shape: const RoundedRectangleBorder(),
      ),
      listTileTheme: ListTileThemeData(
        shape: shape,
        iconColor: cs.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            minimumSize: buttonSize, shape: shape, textStyle: text.labelLarge),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
            minimumSize: buttonSize, shape: shape, textStyle: text.labelLarge),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: shape,
        extendedTextStyle: text.labelLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerLow,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: const OutlineInputBorder(
            borderRadius: radius, borderSide: BorderSide.none),
        enabledBorder: const OutlineInputBorder(
            borderRadius: radius, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: cs.primary, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: cs.error, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: cs.error, width: 2)),
        labelStyle: TextStyle(color: cs.onSurfaceVariant),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surface,
        elevation: 0,
        shape: shape,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
        backgroundColor: cs.onSurface,
        contentTextStyle: TextStyle(color: cs.surface, fontSize: 15),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: cs.primary),
      sliderTheme: base.sliderTheme,
    );
  }
}

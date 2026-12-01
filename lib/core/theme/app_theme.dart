import 'package:flutter/material.dart';
import 'package:happybee/core/theme/brand_colors.dart';

/// Tipografía principal (títulos, botones): Louis George Cafe Bold.
const String kHeadingFont = 'LouisGeorgeCafe';

/// Tipografía secundaria (palabra "Bee" y acentos creativos): Heatwood.
const String kAccentFont = 'Heatwood';

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: BrandColors.blue,
    brightness: Brightness.light,
  ).copyWith(
    primary: BrandColors.blue,
    onPrimary: Colors.white,
    secondary: BrandColors.yellow,
    onSecondary: BrandColors.black,
    tertiary: BrandColors.skyDark,
    surface: Colors.white,
    onSurface: BrandColors.black,
    error: BrandColors.error,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: BrandColors.cream,
  );

  final text = base.textTheme.apply(
    bodyColor: BrandColors.black,
    displayColor: BrandColors.black,
  );

  TextStyle? heading(TextStyle? s, {Color color = BrandColors.blue}) =>
      s?.copyWith(fontFamily: kHeadingFont, color: color);

  return base.copyWith(
    textTheme: text.copyWith(
      headlineLarge: heading(text.headlineLarge),
      headlineMedium: heading(text.headlineMedium),
      headlineSmall: heading(text.headlineSmall),
      titleLarge: heading(text.titleLarge),
      titleMedium: heading(text.titleMedium, color: BrandColors.black),
      labelLarge: text.labelLarge?.copyWith(fontFamily: kHeadingFont),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: BrandColors.cream,
      foregroundColor: BrandColors.blue,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: kHeadingFont,
        fontSize: 22,
        color: BrandColors.blue,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BrandColors.yellow,
        foregroundColor: BrandColors.black,
        minimumSize: const Size(88, 54),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: kHeadingFont, fontSize: 18),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: BrandColors.blue,
        minimumSize: const Size(88, 54),
        side: const BorderSide(color: BrandColors.blue, width: 2),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: kHeadingFont, fontSize: 18),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: BrandColors.blue,
        textStyle: const TextStyle(fontFamily: kHeadingFont, fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: BrandColors.skyDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: BrandColors.skyDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: BrandColors.blue, width: 2),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: BrandColors.sky, width: 1.5),
      ),
    ),
  );
}

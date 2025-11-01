import 'package:flutter/material.dart';

class ThemeConfig {
  ThemeConfig._();

  static final ValueNotifier<Color> backgroundBaseColor = ValueNotifier<Color>(
    const Color.fromRGBO(255, 249, 144, 1), // default to gold primary
  );

  static final ValueNotifier<double> backgroundFadeStrength =
      ValueNotifier<double>(0.1);

  static final ValueNotifier<ThemePalette> palette =
      ValueNotifier<ThemePalette>(ThemePalette.gold());

  static void setPalette(ThemePalette newPalette) {
    palette.value = newPalette;
    backgroundBaseColor.value = newPalette.primary;
  }
}

class ThemePalette {
  final Color mainTextColor;
  final Color invertedTextColor;

  final Color primaryLight;
  final Color primary;
  final Color primaryDark;
  final Color primaryVeryDark;
  final Color primaryText;
  final Color primaryBoxShadow;

  final Color secondaryVeryLight;
  final Color secondaryLight;
  final Color secondary;
  final Color secondaryDark;
  final Color secondaryVeryDark;
  final Color secondaryText;

  final List<Color> primaryGradientColors;
  final List<double> primaryGradientStops;

  const ThemePalette({
    required this.mainTextColor,
    required this.invertedTextColor,
    required this.primaryLight,
    required this.primary,
    required this.primaryDark,
    required this.primaryVeryDark,
    required this.primaryText,
    required this.primaryBoxShadow,
    required this.secondaryVeryLight,
    required this.secondaryLight,
    required this.secondary,
    required this.secondaryDark,
    required this.secondaryVeryDark,
    required this.secondaryText,
    required this.primaryGradientColors,
    required this.primaryGradientStops,
  });

  factory ThemePalette.gold() => const ThemePalette(
    mainTextColor: Colors.white,
    invertedTextColor: Colors.black,
    primaryLight: Color.fromRGBO(255, 253, 212, 1),
    primary: Color.fromRGBO(255, 249, 144, 1),
    primaryDark: Color.fromRGBO(186, 173, 111, 1),
    primaryVeryDark: Color.fromRGBO(90, 85, 61, 1),
    primaryText: Color.fromRGBO(255, 249, 144, 1),
    primaryBoxShadow: Color.fromRGBO(255, 244, 122, 0.6),
    secondaryVeryLight: Color.fromRGBO(200, 200, 200, 1),
    secondaryLight: Color.fromRGBO(150, 150, 150, 1),
    secondary: Color.fromRGBO(100, 100, 100, 1),
    secondaryDark: Color.fromRGBO(69, 69, 69, 1),
    secondaryVeryDark: Color.fromRGBO(40, 40, 40, 1),
    secondaryText: Color.fromRGBO(255, 253, 212, 1),
    primaryGradientColors: [
      Color.fromRGBO(130, 123, 46, 1),
      Color.fromRGBO(255, 246, 121, 1),
      Color.fromRGBO(255, 246, 121, 1),
      Color.fromRGBO(154, 147, 62, 1),
    ],
    primaryGradientStops: [0.0, 0.35, 0.65, 1.0],
  );

  factory ThemePalette.amethyst() => const ThemePalette(
    mainTextColor: Colors.white,
    invertedTextColor: Colors.black,
    // Purples
    primaryLight: Color.fromRGBO(233, 213, 255, 1), // #E9D5FF
    primary: Color.fromRGBO(192, 132, 252, 1), // #C084FC
    primaryDark: Color.fromRGBO(139, 92, 246, 1), // #8B5CF6
    primaryVeryDark: Color.fromRGBO(91, 33, 182, 1), // #5B21B6
    primaryText: Color.fromRGBO(216, 180, 254, 1), // #D8B4FE
    primaryBoxShadow: Color.fromRGBO(192, 132, 252, 0.55),
    // Greys (reuse)
    secondaryVeryLight: Color.fromRGBO(200, 200, 200, 1),
    secondaryLight: Color.fromRGBO(150, 150, 150, 1),
    secondary: Color.fromRGBO(100, 100, 100, 1),
    secondaryDark: Color.fromRGBO(69, 69, 69, 1),
    secondaryVeryDark: Color.fromRGBO(40, 40, 40, 1),
    secondaryText: Color.fromRGBO(233, 213, 255, 1),
    // Horizontal primary gradient
    primaryGradientColors: [
      Color.fromRGBO(109, 40, 217, 1), // #6D28D9
      Color.fromRGBO(192, 132, 252, 1), // #C084FC
      Color.fromRGBO(192, 132, 252, 1), // #C084FC
      Color.fromRGBO(91, 33, 182, 1), // #5B21B6
    ],
    primaryGradientStops: [0.0, 0.35, 0.65, 1.0],
  );
}

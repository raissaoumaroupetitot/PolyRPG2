import 'package:flutter/material.dart';

class ThemeConfig {
  ThemeConfig._();

  static final ValueNotifier<Color> backgroundBaseColor = ValueNotifier<Color>(
    const Color(0xFF101217),
  );

  static final ValueNotifier<double> backgroundFadeStrength =
      ValueNotifier<double>(0.1);

  // Palette for primary/secondary brand colors (e.g., gold theme)
  static final ValueNotifier<ThemePalette> palette =
      ValueNotifier<ThemePalette>(ThemePalette.gold());

  static void setPalette(ThemePalette newPalette) => palette.value = newPalette;
}

/// Describes a color palette for the app (mimics heavy client's SCSS tokens).
class ThemePalette {
  final Color mainTextColor;
  final Color invertedTextColor;

  // Primary range (gold)
  final Color primaryLight;
  final Color primary;
  final Color primaryDark;
  final Color primaryVeryDark;
  final Color primaryText; // typically equals primary
  final Color primaryBoxShadow; // rgba-like color for glow

  // Secondary greys (can be extended/used later)
  final Color secondaryVeryLight;
  final Color secondaryLight;
  final Color secondary;
  final Color secondaryDark;
  final Color secondaryVeryDark;
  final Color secondaryText;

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
  });

  // Primary gradient colors for buttons (mimics --primary-gradient)
  List<Color> get primaryGradientColors => const [
    Color.fromRGBO(130, 123, 46, 1), // start
    Color.fromRGBO(255, 246, 121, 1), // 35%
    Color.fromRGBO(255, 246, 121, 1), // 65%
    Color.fromRGBO(154, 147, 62, 1), // end
  ];

  // Stops aligned with the CSS definition
  List<double> get primaryGradientStops => const [0.0, 0.35, 0.65, 1.0];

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
  );
}

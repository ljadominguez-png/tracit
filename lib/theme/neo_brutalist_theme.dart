import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppThemeMode {
  defaultLime(
    label: 'Default',
    tooltip: 'Default Theme',
    swatchColor: Color(0xFFD4FF00),
    backdropColor: Color(0xFFD4FF00),
    backdropWaveColor: Color(0xFFBCE600),
    accentColor: Color(0xFFD4FF00),
    accentSoftColor: Color(0xFFF3FFAD),
  ),
  blue(
    label: 'Blue',
    tooltip: 'Blue Theme',
    swatchColor: Color(0xFF38BDF8),
    backdropColor: Color(0xFF38BDF8),
    backdropWaveColor: Color(0xFF0EA5E9),
    accentColor: Color(0xFF38BDF8),
    accentSoftColor: Color(0xFFE0F2FE),
  ),
  pink(
    label: 'Pink',
    tooltip: 'Pink Theme',
    swatchColor: Color(0xFFFF70A6),
    backdropColor: Color(0xFFFF70A6),
    backdropWaveColor: Color(0xFFF45192),
    accentColor: Color(0xFFFF70A6),
    accentSoftColor: Color(0xFFFFE4EF),
  );

  const AppThemeMode({
    required this.label,
    required this.tooltip,
    required this.swatchColor,
    required this.backdropColor,
    required this.backdropWaveColor,
    required this.accentColor,
    required this.accentSoftColor,
  });

  final String label;
  final String tooltip;
  final Color swatchColor;
  final Color backdropColor;
  final Color backdropWaveColor;
  final Color accentColor;
  final Color accentSoftColor;
}

class NeoPalette {
  const NeoPalette({required this.mode});

  final AppThemeMode mode;

  Color get desktopBackdrop => mode.backdropColor;
  Color get desktopBackdropWave => mode.backdropWaveColor;
  Color get accent => mode.accentColor;
  Color get accentSoft => mode.accentSoftColor;
  Color get swatch => mode.swatchColor;
}

class NeoColors {
  // Neutral surfaces & high-contrast neo-brutalist ink
  static const Color topPanelBg = Color(0xFF111111);
  static const Color windowShellBg = Color(0xFFF6F5F0);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color cardWell = Color(0xFFF6F5F0);

  // Semantic outcome colors
  static const Color electricLime = Color(0xFFD4FF00);
  static const Color fedoraBlue = Color(0xFF38BDF8);
  static const Color fedoraBlueLight = Color(0xFFE0F2FE);
  static const Color accentAmber = Color(0xFFD4FF00);
  static const Color accentAmberLight = Color(0xFFF3FFAD);
  static const Color hitGreen = Color(0xFF15803D);
  static const Color hitGreenLight = Color(0xFFDCFCE7);
  static const Color faultRed = Color(0xFFE11D48);
  static const Color faultRedLight = Color(0xFFFFE4EC);

  static const Color inkBlack = Color(0xFF111111);
  static const Color inkMuted = Color(0xFF4B5563);
  static const Color pureWhite = Color(0xFFFFFFFF);

  static const List<BoxShadow> hardShadowMd = [
    BoxShadow(
      color: inkBlack,
      offset: Offset(4, 4),
      blurRadius: 0,
    ),
  ];

  static const List<BoxShadow> hardShadowLg = [
    BoxShadow(
      color: inkBlack,
      offset: Offset(6, 6),
      blurRadius: 0,
    ),
  ];

  static const List<BoxShadow> hardShadowSm = [
    BoxShadow(
      color: inkBlack,
      offset: Offset(2, 2),
      blurRadius: 0,
    ),
  ];
}

ThemeData buildNeoFedoraTheme([AppThemeMode mode = AppThemeMode.defaultLime]) {
  final base = ThemeData.light(useMaterial3: true);
  final spaceGrotesk = GoogleFonts.spaceGroteskTextTheme(base.textTheme).apply(
    bodyColor: NeoColors.inkBlack,
    displayColor: NeoColors.inkBlack,
  );

  return base.copyWith(
    scaffoldBackgroundColor: mode.backdropColor,
    textTheme: spaceGrotesk,
    colorScheme: ColorScheme.light(
      primary: mode.accentColor,
      onPrimary: NeoColors.inkBlack,
      primaryContainer: mode.accentSoftColor,
      onPrimaryContainer: NeoColors.inkBlack,
      secondary: mode.accentColor,
      onSecondary: NeoColors.inkBlack,
      surface: NeoColors.windowShellBg,
      onSurface: NeoColors.inkBlack,
      outline: NeoColors.inkBlack,
    ),
  );
}

TextStyle monoStyle({
  double fontSize = 12,
  FontWeight fontWeight = FontWeight.w700,
  Color color = NeoColors.inkBlack,
}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
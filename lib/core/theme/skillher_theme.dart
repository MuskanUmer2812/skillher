import 'package:flutter/material.dart';

/// Material Design 3 theme and vibrant gender-inclusive design tokens aligned
/// with SkillHer_System_Design_Document.pdf (Section 04, WF-01 to WF-15).
class SkillHerTheme {
  SkillHerTheme._();

  // Vibrant Jewel-Tone Palette (attractive & balanced for Male & Female users)
  static const Color navy = Color(0xFF1E1B4B); // Deep Royal Indigo for sharp headings
  static const Color indigo = Color(0xFF4F46E5); // Electric Indigo primary accent
  static const Color purple = Color(0xFF7C3AED); // Bright Royal Violet
  static const Color teal = Color(0xFF0D9488); // Vivid Emerald-Teal accent
  static const Color rose = Color(0xFFE11D48); // Vibrant Coral-Rose highlight
  static const Color amber = Color(0xFFF59E0B); // Sunny Gold for ratings & stars
  static const Color blue = Color(0xFF2563EB); // Bright Ocean Blue

  // Luminous Canvas & Elevated Card Surfaces (never flat/washed-out)
  static const Color surface = Color(0xFFEEF2FF);
  static const Color bgTop = Color(0xFFE0E7FF);
  static const Color bgMid = Color(0xFFECFEFF);
  static const Color bgBottom = Color(0xFFFCE7F3);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color infoSurface = Color(0xFFCCFBF1);
  static const Color indigoTint = Color(0xFFE0E7FF);
  static const Color roseTint = Color(0xFFFFE4E6);
  static const Color border = Color(0xFFC7D2FE);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);

  // Shared Gradients & Elevated Ambient Shadows
  static const LinearGradient screenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[bgTop, bgMid, bgBottom],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[indigo, teal],
  );

  static const LinearGradient heroBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF312E81), indigo, teal],
  );

  static const List<BoxShadow> elevatedShadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x1F4F46E5),
      blurRadius: 18,
      offset: Offset(0, 7),
    ),
    BoxShadow(
      color: Color(0x140D9488),
      blurRadius: 8,
      offset: Offset(0, 3),
    ),
  ];

  // Layout Grid Tokens (Page 11: 8dp spacing, rounded elevated cards)
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double cardRadius = 14.0;

  /// Returns a vivid jewel-tone circle + gradient pair for each of the 7 SRS categories.
  static ({Color circleBg, Color iconColor, Color gradStart, Color gradEnd})
      categoryPalette(String categoryId) {
    switch (categoryId) {
      case 'stitching':
        return (
          circleBg: const Color(0xFFE11D48),
          iconColor: Colors.white,
          gradStart: const Color(0xFFFFE4E6),
          gradEnd: const Color(0xFFFCE7F3),
        );
      case 'makeup-beauty':
        return (
          circleBg: const Color(0xFF9333EA),
          iconColor: Colors.white,
          gradStart: const Color(0xFFF3E8FF),
          gradEnd: const Color(0xFFFAE8FF),
        );
      case 'graphic-design':
        return (
          circleBg: const Color(0xFFEA580C),
          iconColor: Colors.white,
          gradStart: const Color(0xFFFFEDD5),
          gradEnd: const Color(0xFFFEF3C7),
        );
      case 'content-writing':
        return (
          circleBg: const Color(0xFF2563EB),
          iconColor: Colors.white,
          gradStart: const Color(0xFFDBEAFE),
          gradEnd: const Color(0xFFE0E7FF),
        );
      case 'digital-marketing':
        return (
          circleBg: const Color(0xFF0D9488),
          iconColor: Colors.white,
          gradStart: const Color(0xFFCCFBF1),
          gradEnd: const Color(0xFFCFFAFE),
        );
      case 'web-development':
        return (
          circleBg: const Color(0xFF4F46E5),
          iconColor: Colors.white,
          gradStart: const Color(0xFFE0E7FF),
          gradEnd: const Color(0xFFDBEAFE),
        );
      default:
        return (
          circleBg: const Color(0xFFD97706),
          iconColor: Colors.white,
          gradStart: const Color(0xFFFEF3C7),
          gradEnd: const Color(0xFFFFEDD5),
        );
    }
  }

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: indigo,
      primary: indigo,
      secondary: teal,
      tertiary: rose,
      surface: surface,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 3,
        shadowColor: const Color(0x224F46E5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardSurface,
        selectedColor: indigo,
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurface,
        hintStyle: const TextStyle(
          color: textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: const BorderSide(color: border, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: const BorderSide(color: border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: const BorderSide(color: teal, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: BorderSide(color: colorScheme.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: BorderSide(color: colorScheme.error, width: 2.0),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: indigo,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: const Color(0x404F46E5),
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navy,
          backgroundColor: cardSurface,
          minimumSize: const Size(double.infinity, 48),
          side: const BorderSide(color: Color(0xFFA5B4FC), width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

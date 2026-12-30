import 'package:flutter/material.dart';

/// Material Design 3 theme and refined gender-inclusive design tokens aligned
/// with SkillHer_System_Design_Document.pdf (Section 04, WF-01 to WF-15).
class SkillHerTheme {
  SkillHerTheme._();

  // Executive Bright Palette (crisp contrast, attractive for Male & Female users)
  static const Color navy = Color(0xFF0F172A); // Deep Slate Ink for headings
  static const Color indigo = Color(0xFF4F46E5); // Royal Electric Indigo primary
  static const Color indigoDark = Color(0xFF3730A3);
  static const Color purple = Color(0xFF7C3AED); // Royal Violet highlight
  static const Color teal = Color(0xFF0D9488); // Crisp Emerald-Teal secondary
  static const Color tealDark = Color(0xFF0F766E);
  static const Color rose = Color(0xFFE11D48); // Coral-Rose accent
  static const Color amber = Color(0xFFD97706); // Warm Amber for ratings/stars
  static const Color blue = Color(0xFF2563EB); // Clean Ocean Blue

  // Clean Luminous Surfaces & Crisp Hairline Borders
  static const Color surface = Color(0xFFF5F7FC);
  static const Color bgTop = Color(0xFFF1F5FF);
  static const Color bgMid = Color(0xFFF8FAFC);
  static const Color bgBottom = Color(0xFFF0FDFA);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color infoSurface = Color(0xFFCCFBF1);
  static const Color indigoTint = Color(0xFFEEF2FF);
  static const Color roseTint = Color(0xFFFFE4E6);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  // Subtle Atmospheric Gradient & Hero Gradients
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
    colors: <Color>[Color(0xFF1E1B4B), indigo, teal],
  );

  // Airy multi-layer SaaS card shadows
  static const List<BoxShadow> elevatedShadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x0D0F172A),
      blurRadius: 20,
      offset: Offset(0, 6),
    ),
    BoxShadow(
      color: Color(0x084F46E5),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  // Layout Grid & Responsive Breakpoints
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double cardRadius = 14.0;

  /// Returns an appropriate max content width for mobile (`<=860`) vs web Chrome.
  static double maxContentWidth(double viewportWidth) =>
      viewportWidth >= 900 ? 1020 : 480;

  /// Shared pro card decoration with crisp 1px hairline border and ambient shadow.
  static BoxDecoration proCardDecoration({
    Color color = cardSurface,
    Color borderColor = border,
    double radius = 18.0,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1.0),
      boxShadow: elevatedShadow,
    );
  }

  /// Returns a vivid jewel-tone circle + soft gradient pair for the 7 SRS categories.
  static ({Color circleBg, Color iconColor, Color gradStart, Color gradEnd})
      categoryPalette(String categoryId) {
    switch (categoryId) {
      case 'stitching':
        return (
          circleBg: const Color(0xFFE11D48),
          iconColor: Colors.white,
          gradStart: const Color(0xFFFFF1F2),
          gradEnd: const Color(0xFFFCE7F3),
        );
      case 'makeup-beauty':
        return (
          circleBg: const Color(0xFF7C3AED),
          iconColor: Colors.white,
          gradStart: const Color(0xFFF5F3FF),
          gradEnd: const Color(0xFFFAE8FF),
        );
      case 'graphic-design':
        return (
          circleBg: const Color(0xFFEA580C),
          iconColor: Colors.white,
          gradStart: const Color(0xFFFFF7ED),
          gradEnd: const Color(0xFFFEF3C7),
        );
      case 'content-writing':
        return (
          circleBg: const Color(0xFF2563EB),
          iconColor: Colors.white,
          gradStart: const Color(0xFFEFF6FF),
          gradEnd: const Color(0xFFE0E7FF),
        );
      case 'digital-marketing':
        return (
          circleBg: const Color(0xFF0D9488),
          iconColor: Colors.white,
          gradStart: const Color(0xFFF0FDFA),
          gradEnd: const Color(0xFFCCFBF1),
        );
      case 'web-development':
        return (
          circleBg: const Color(0xFF4F46E5),
          iconColor: Colors.white,
          gradStart: const Color(0xFFEEF2FF),
          gradEnd: const Color(0xFFE0E7FF),
        );
      default:
        return (
          circleBg: const Color(0xFFD97706),
          iconColor: Colors.white,
          gradStart: const Color(0xFFFFFBEB),
          gradEnd: const Color(0xFFFEF3C7),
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
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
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
        fillColor: const Color(0xFFF8FAFC),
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
          borderSide: const BorderSide(color: borderStrong, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: const BorderSide(color: borderStrong, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: const BorderSide(color: indigo, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: BorderSide(color: colorScheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: BorderSide(color: colorScheme.error, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: indigo,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navy,
          backgroundColor: cardSurface,
          minimumSize: const Size(double.infinity, 48),
          side: const BorderSide(color: borderStrong, width: 1.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

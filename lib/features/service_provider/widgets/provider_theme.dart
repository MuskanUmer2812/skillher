import 'package:flutter/material.dart';

import '../models/provider_models.dart';

/// Single-color professional executive palette for the Service Provider module.
/// Primary brand color: Executive Indigo (`#3730A3`) paired strictly with
/// crisp white surfaces and cool slate neutrals (no multi-color combinations).
class ProviderTheme {
  ProviderTheme._();

  // Single Professional Accent Color + Tints
  static const Color primary = Color(0xFF3730A3);
  static const Color primaryDark = Color(0xFF1E1B4B);
  static const Color primaryTint = Color(0xFFEEF2FF);

  // Unified aliases keeping a single cohesive color family across all widgets
  static const Color berry = primary;
  static const Color berryDark = primaryDark;
  static const Color orchid = primary;
  static const Color teal = primary;
  static const Color emerald = primary;
  static const Color amber = primary;
  static const Color crimson = Color(0xFFDC2626); // Destructive / declined only

  // Clean Neutral Surfaces & Typography
  static const Color ink = Color(0xFF0F172A);
  static const Color muted = Color(0xFF64748B);
  static const Color bgTop = Color(0xFFF8FAFC);
  static const Color bgMid = Color(0xFFF8FAFC);
  static const Color bgBottom = Color(0xFFF8FAFC);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color roseTint = primaryTint;
  static const Color orchidTint = primaryTint;
  static const Color tealTint = primaryTint;
  static const Color amberTint = primaryTint;
  static const Color border = Color(0xFFE2E8F0);

  // Flat single-tone surface & hero fills (no multi-color rainbow gradients)
  static const LinearGradient screenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[bgTop, bgBottom],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[primary, primary],
  );

  static const List<BoxShadow> cardShadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static BoxDecoration cardDecoration({
    Color color = surfaceCard,
    Color borderColor = border,
    double radius = 16.0,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1.0),
      boxShadow: cardShadow,
    );
  }

  static ({Color bg, Color fg}) statusColors(OrderLifecycleStatus status) {
    if (status == OrderLifecycleStatus.declined) {
      return (bg: const Color(0xFFFEF2F2), fg: crimson);
    }
    if (status == OrderLifecycleStatus.pending) {
      return (bg: const Color(0xFFF1F5F9), fg: muted);
    }
    return (bg: primaryTint, fg: primary);
  }

  static double maxContentWidth(double width) => width >= 900 ? 1040 : 520;
}

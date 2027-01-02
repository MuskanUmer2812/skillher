import 'package:flutter/material.dart';

/// Executive Indigo single-color theme tokens matching SkillHer's design system:
/// crisp white surfaces, slate borders, and deep indigo accents.
class AdminTheme {
  AdminTheme._();

  static const Color primary = Color(0xFF3730A3);
  static const Color primaryDark = Color(0xFF1E1B4B);
  static const Color primaryTint = Color(0xFFEEF2FF);
  static const Color crimson = Color(0xFFDC2626);
  static const Color crimsonTint = Color(0xFFFEF2F2);

  static const Color ink = Color(0xFF0F172A);
  static const Color muted = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);

  static const List<BoxShadow> cardShadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static BoxDecoration cardDecoration({
    Color color = surface,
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

  static double maxContentWidth(double width) => width >= 900 ? 1040 : 540;
}

/// Centered responsive body wrapper used across all Administrator screens.
class AdminResponsiveBody extends StatelessWidget {
  const AdminResponsiveBody({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AdminTheme.maxContentWidth(constraints.maxWidth),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Clean status pill badge for Users, Categories, and Listings.
class AdminStatusPill extends StatelessWidget {
  const AdminStatusPill({
    super.key,
    required this.label,
    this.isDestructive = false,
    this.isNeutral = false,
  });

  final String label;
  final bool isDestructive;
  final bool isNeutral;

  @override
  Widget build(BuildContext context) {
    final bg = isDestructive
        ? AdminTheme.crimsonTint
        : isNeutral
            ? const Color(0xFFF1F5F9)
            : AdminTheme.primaryTint;
    final fg = isDestructive
        ? AdminTheme.crimson
        : isNeutral
            ? AdminTheme.muted
            : AdminTheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Non-admin authorization block displayed if any unauthorized user reaches
/// an Administrator route.
class AdminAccessBlockedView extends StatelessWidget {
  const AdminAccessBlockedView({
    super.key,
    this.onBackToLogin,
  });

  final VoidCallback? onBackToLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            decoration: AdminTheme.cardDecoration(radius: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AdminTheme.crimsonTint,
                  child: Icon(
                    Icons.admin_panel_settings_outlined,
                    color: AdminTheme.crimson,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Administrator Access Only',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AdminTheme.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Only an authenticated Admin account can open SkillHer administration and moderation screens.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AdminTheme.muted,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                if (onBackToLogin != null) ...[
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: onBackToLogin,
                    style: FilledButton.styleFrom(
                      backgroundColor: AdminTheme.primary,
                      minimumSize: const Size(0, 44),
                    ),
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: const Text('Go to Login'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void showAdminSnackBar(
  BuildContext context, {
  required String message,
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: isError ? AdminTheme.crimson : AdminTheme.primaryDark,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 72),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}

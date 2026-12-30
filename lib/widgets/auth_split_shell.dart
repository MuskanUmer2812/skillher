import 'package:flutter/material.dart';

import '../core/theme/skillher_theme.dart';

/// Responsive Auth / Onboarding shell displaying one centered, elevated card
/// across Desktop/Web and Mobile viewports without any extra side box.
class SkillHerAuthSplitShell extends StatelessWidget {
  const SkillHerAuthSplitShell({
    super.key,
    required this.formChild,
    this.mobileMaxWidth = 460,
    this.tagline = 'Trusted Skill Learning & Service Marketplace',
  });

  final Widget formChild;
  final double mobileMaxWidth;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        final cardWidth = isWide && mobileMaxWidth < 460 ? 460.0 : mobileMaxWidth;

        return Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 24 : SkillHerTheme.spacingMd,
              vertical: isWide ? 28 : SkillHerTheme.spacingMd,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: cardWidth),
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  isWide ? 24 : 18,
                  isWide ? 24 : 18,
                  isWide ? 24 : 18,
                  isWide ? 26 : 22,
                ),
                decoration: SkillHerTheme.proCardDecoration(radius: 24),
                child: formChild,
              ),
            ),
          ),
        );
      },
    );
  }
}

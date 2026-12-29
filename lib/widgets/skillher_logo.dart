import 'package:flutter/material.dart';

import '../core/theme/skillher_theme.dart';

/// Compact SkillHer emblem matching the dark navy badge with teal emblem
/// and rose accent dot in WF-01 and WF-02.
class SkillHerLogo extends StatelessWidget {
  const SkillHerLogo({
    super.key,
    this.size = 48,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final badgeDiameter = size * 0.56;
    final dotSize = size * 0.18;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SkillHerTheme.navy,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: badgeDiameter,
              height: badgeDiameter,
              decoration: const BoxDecoration(
                color: SkillHerTheme.teal,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.star_rounded,
                color: Colors.white,
                size: badgeDiameter * 0.68,
              ),
            ),
            Positioned(
              top: -dotSize * 0.15,
              right: -dotSize * 0.15,
              child: Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  color: SkillHerTheme.rose,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: SkillHerTheme.navy,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

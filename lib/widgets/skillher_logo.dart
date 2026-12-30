import 'package:flutter/material.dart';

import '../core/theme/skillher_theme.dart';

/// Vibrant SkillHer emblem featuring an Indigo-to-Teal gradient badge,
/// glowing Mint-Teal emblem, and Coral-Rose spark dot.
class SkillHerLogo extends StatelessWidget {
  const SkillHerLogo({
    super.key,
    this.size = 48,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final badgeDiameter = size * 0.58;
    final dotSize = size * 0.2;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: SkillHerTheme.heroBannerGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x384F46E5),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: badgeDiameter,
              height: badgeDiameter,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF14B8A6), Color(0xFF0D9488)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.star_rounded,
                color: Colors.white,
                size: badgeDiameter * 0.7,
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
                    color: Colors.white,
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

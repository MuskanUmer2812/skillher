import 'package:flutter/material.dart';

import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_logo.dart';

/// WF-01 Splash & 3-Slide Onboarding aligned with SkillHer SRS Page 11.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.onGetStarted,
    required this.onLoginTap,
  });

  /// Navigates to WF-03 Register & Role Selection.
  final VoidCallback onGetStarted;

  /// Navigates to WF-02 Login Screen.
  final VoidCallback onLoginTap;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const List<({IconData icon, Color accent, String title, String body})>
      _slides = <({IconData icon, Color accent, String title, String body})>[
    (
      icon: Icons.auto_awesome_rounded,
      accent: SkillHerTheme.teal,
      title: 'Build Skills. Grow Income.',
      body:
          'Discover tutorials, connect with teachers, and offer or request trusted services.',
    ),
    (
      icon: Icons.work_outline_rounded,
      accent: SkillHerTheme.rose,
      title: '7 Practical Skill Categories',
      body:
          'Stitching, Makeup, Graphic Design, Writing, Digital Marketing, Web Dev & Freelancing.',
    ),
    (
      icon: Icons.verified_user_outlined,
      accent: SkillHerTheme.navy,
      title: 'Safe Learning & Earning Hub',
      body:
          'Women learn, mentor & showcase portfolios while male and female customers book verified services.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: SkillHerTheme.screenGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 540 : 440),
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: SkillHerTheme.spacingMd,
                      vertical: isWide ? 28 : SkillHerTheme.spacingSm,
                    ),
                    padding: EdgeInsets.all(isWide ? 28 : 20),
                    decoration: isWide
                        ? SkillHerTheme.proCardDecoration(radius: 26)
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 6),
                        const Center(child: SkillHerLogo(size: 68)),
                        const SizedBox(height: 12),
                        const Text(
                          'SkillHer',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: SkillHerTheme.navy,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'LEARN • OFFER • EARN',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: SkillHerTheme.teal,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Expanded(
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _slides.length,
                            onPageChanged: (index) {
                              setState(() => _currentIndex = index);
                            },
                            itemBuilder: (context, index) {
                              final slide = _slides[index];
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 2,
                                ),
                                padding: const EdgeInsets.all(22),
                                decoration: SkillHerTheme.proCardDecoration(
                                  radius: 22,
                                ),
                                child: Center(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 78,
                                          height: 78,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: <Color>[
                                                slide.accent,
                                                SkillHerTheme.indigo,
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            shape: BoxShape.circle,
                                            boxShadow: const <BoxShadow>[
                                              BoxShadow(
                                                color: Color(0x2E4F46E5),
                                                blurRadius: 16,
                                                offset: Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            slide.icon,
                                            size: 38,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                        Text(
                                          slide.title,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: SkillHerTheme.navy,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          slide.body,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: SkillHerTheme.textSecondary,
                                            fontSize: 13,
                                            height: 1.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children:
                              List<Widget>.generate(_slides.length, (index) {
                            final active = index == _currentIndex;
                            return GestureDetector(
                              onTap: () => _pageController.animateToPage(
                                index,
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOut,
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                width: active ? 26 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: active
                                      ? SkillHerTheme.indigo
                                      : SkillHerTheme.borderStrong,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: widget.onGetStarted,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 52),
                          ),
                          child: const Text('Get Started'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: widget.onLoginTap,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                          ),
                          child: const Text('Already have an account? Login'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

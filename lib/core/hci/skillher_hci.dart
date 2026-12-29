import 'package:flutter/material.dart';

import '../../features/home/models/home_models.dart';

/// Shared HCI (Human-Computer Interaction) strings for Login (English + Voice Guide)
/// and Home Dashboard (bilingual English LTR and simple Urdu RTL, SRS Page 14).
class SkillHerStrings {
  SkillHerStrings._();

  // ── Login Screen (WF-02) ─────────────────────────────────────────────────
  static const String loginVoiceHelp =
      'Enter your email and 8-character password. Tap the eye icon to check what you typed.';

  // ── Home Dashboard (WF-04) ───────────────────────────────────────────────
  static String voiceGuideButton(bool isUrdu) =>
      isUrdu ? 'آواز رہنمائی' : 'Voice Guide';

  static String greeting(bool isUrdu) =>
      isUrdu ? 'السلام علیکم،' : 'Assalam-o-Alaikum,';

  static String searchHint(bool isUrdu) => isUrdu
      ? 'مہارت، استاد یا سروس تلاش کریں...'
      : 'Search skills, teachers, services...';

  static String categoriesTitle(bool isUrdu) =>
      isUrdu ? 'مہارتیں (7)' : 'Categories (7)';

  static String seeAll(bool isUrdu) => isUrdu ? 'سب دیکھیں' : 'See All';

  static String reset(bool isUrdu) => isUrdu ? 'دوبارہ سیٹ' : 'Reset';

  static String optionalForYou(bool isUrdu) =>
      isUrdu ? 'آپ کے لیے خاص' : 'OPTIONAL • FOR YOU';

  static String recommendedTitle(bool isUrdu) =>
      isUrdu ? 'تجویز کردہ مہارتیں اور اساتذہ' : 'Recommended Skills & Tutors';

  static String recommendedSubtitle(bool isUrdu) => isUrdu
      ? 'آپ کی سلائی اور ڈیزائن دلچسپی کی بنیاد پر →'
      : 'Based on your Stitching & Design interests →';

  static String featuredServices(bool isUrdu) =>
      isUrdu ? 'نمایاں خدمات' : 'Featured Services';

  static String viewAll(bool isUrdu) => isUrdu ? 'سب دیکھیں' : 'View All';

  static String popularTutorials(bool isUrdu) =>
      isUrdu ? 'مقبول اسباق' : 'Popular Tutorials';

  static String learnLabel(bool isUrdu) => isUrdu ? 'سیکھیں' : 'Learn';

  static String tabHome(bool isUrdu) => isUrdu ? 'ہوم' : 'Home';
  static String tabLearn(bool isUrdu) => isUrdu ? 'سیکھیں' : 'Learn';
  static String tabServices(bool isUrdu) => isUrdu ? 'خدمات' : 'Services';
  static String tabChat(bool isUrdu) => isUrdu ? 'چیٹ' : 'Chat';
  static String tabProfile(bool isUrdu) => isUrdu ? 'پروفائل' : 'Profile';

  static String roleLabel(SkillHerRole role, bool isUrdu) {
    if (!isUrdu) return role.label;
    return switch (role) {
      SkillHerRole.learner => 'طالبہ',
      SkillHerRole.provider => 'سروس فراہم کنندہ',
      SkillHerRole.teacher => 'استاد',
      SkillHerRole.customer => 'صارف',
      SkillHerRole.admin => 'ایڈمن',
    };
  }

  static String categoryLabel(SkillCategory category, bool isUrdu) {
    if (!isUrdu) return category.label;
    return switch (category.id) {
      'stitching' => 'سلائی',
      'makeup-beauty' => 'میک اپ',
      'graphic-design' => 'گرافک ڈیزائن',
      'content-writing' => 'تحریر',
      'digital-marketing' => 'مارکیٹنگ',
      'web-development' => 'ویب ڈیزائن',
      _ => 'فری لانسنگ',
    };
  }

  /// One-tap quick note suggestions so low-literacy users can book without typing.
  static List<String> quickBookingNotes(bool isUrdu) => isUrdu
      ? const <String>[
          '2 سوٹ سلائی کروانے ہیں',
          'گھر پر وزٹ چاہیے',
          'جلدی کام درکار ہے',
          'اپنا ڈیزائن ساتھ دوں گی',
        ]
      : const <String>[
          '2 formal suits',
          'Home visit needed',
          'Urgent delivery',
          'Custom design',
        ];
}

/// Accessible 1-tap toggle switching between English (LTR) and Urdu (RTL).
class SkillHerLanguageToggle extends StatelessWidget {
  /// Creates a [SkillHerLanguageToggle] pill button.
  const SkillHerLanguageToggle({
    super.key,
    required this.isUrdu,
    required this.onChanged,
    this.activeColor = const Color(0xFF142F4C),
    this.borderColor = const Color(0xFFE2E8F0),
  });

  /// Whether Urdu (RTL) mode is currently active.
  final bool isUrdu;

  /// Callback invoked with the new language mode (`true` = Urdu, `false` = English).
  final ValueChanged<bool> onChanged;

  /// Active pill highlight color.
  final Color activeColor;

  /// Subtle pill outline color.
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isUrdu ? 'Switch language to English' : 'اردو زبان منتخب کریں',
      child: Container(
        height: 40,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOption(
              label: 'EN',
              selected: !isUrdu,
              onTap: () => onChanged(false),
            ),
            _buildOption(
              label: 'اردو',
              selected: isUrdu,
              onTap: () => onChanged(true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : activeColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Accessible audio-guidance button (ready to connect `flutter_tts` later).
class SkillHerVoiceGuideButton extends StatelessWidget {
  /// Creates a [SkillHerVoiceGuideButton] with clear icon + short label.
  const SkillHerVoiceGuideButton({
    super.key,
    required this.isUrdu,
    required this.isActive,
    required this.onTap,
    this.accentColor = const Color(0xFF2A7F8E),
    this.surfaceColor = const Color(0xFFF1F5F9),
  });

  final bool isUrdu;
  final bool isActive;
  final VoidCallback onTap;
  final Color accentColor;
  final Color surfaceColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isActive ? accentColor : surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? accentColor : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? Icons.volume_up_rounded : Icons.volume_up_outlined,
                size: 18,
                color: isActive ? Colors.white : accentColor,
              ),
              const SizedBox(width: 6),
              Text(
                SkillHerStrings.voiceGuideButton(isUrdu),
                style: TextStyle(
                  color: isActive ? Colors.white : accentColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dismissible visual voice-guide card giving plain-language instructions.
class SkillHerVoiceGuideCard extends StatelessWidget {
  /// Creates a [SkillHerVoiceGuideCard] banner.
  const SkillHerVoiceGuideCard({
    super.key,
    required this.message,
    required this.onClose,
    this.accentColor = const Color(0xFF2A7F8E),
    this.backgroundColor = const Color(0xFFF1F5F9),
  });

  final String message;
  final VoidCallback onClose;
  final Color accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor),
      ),
      child: Row(
        children: [
          Icon(Icons.record_voice_over_rounded, color: accentColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: accentColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
          IconButton(
            onPressed: onClose,
            tooltip: 'Close guide',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: Icon(Icons.close_rounded, size: 18, color: accentColor),
          ),
        ],
      ),
    );
  }
}

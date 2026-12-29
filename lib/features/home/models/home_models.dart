import 'package:flutter/material.dart';

/// Supported user roles in SkillHer defined in
/// SkillHer_System_Design_Document.pdf (Pages 2, 6, 8, 10).
/// Women may hold multiple roles (`learner`, `provider`, `teacher`) simultaneously;
/// `customer` is open to both Male and Female users; `admin` is staff-only.
enum SkillHerRole {
  /// Woman / any learner browsing tutorials, bookmarking guides, and contacting mentors.
  learner(
    id: 'learner',
    label: 'Learner',
    subtitle: 'Browse tutorials & connect with mentors',
  ),

  /// Woman service provider publishing listings and handling customer requests.
  provider(
    id: 'provider',
    label: 'Provider',
    subtitle: 'Offer services, manage requests & earn',
  ),

  /// Woman teacher/mentor publishing video/PDF courses and answering learner Q&A.
  teacher(
    id: 'teacher',
    label: 'Teacher',
    subtitle: 'Publish courses & guide learners',
  ),

  /// Male or Female customer browsing active services and booking providers.
  customer(
    id: 'customer',
    label: 'Customer',
    subtitle: 'Explore services across 7 categories & book',
  ),

  /// Restricted platform staff role gating WF-14 / WF-15 Admin Console.
  admin(
    id: 'admin',
    label: 'Admin',
    subtitle: 'Moderate listings, verify users & block Cooking',
  );

  /// Creates a [SkillHerRole] metadata entry.
  const SkillHerRole({
    required this.id,
    required this.label,
    required this.subtitle,
  });

  /// Exact lowercase string stored inside Firestore `users/{uid}.roles[]`.
  final String id;

  /// Human-readable badge title shown in the Home Dashboard header.
  final String label;

  /// Short summary describing what this active mode unlocks.
  final String subtitle;
}

/// Represents a role-adaptive shortcut card shown on WF-04 Home Dashboard
/// (aligned with Page 14 "Adaptive UI: Single app adapts actions by roles[]").
class RoleQuickAction {
  /// Creates an immutable [RoleQuickAction] shortcut.
  const RoleQuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.targetWireframe,
  });

  /// Action card title (e.g., "Post Service").
  final String title;

  /// Concise description or counter (e.g., "2 Pending").
  final String subtitle;

  /// Leading Material icon representing the action.
  final IconData icon;

  /// Accent color from SkillHer M3 tokens (Navy, Teal, or Rose).
  final Color accentColor;

  /// Target screen reference in the SRS (e.g., "WF-13", "WF-10", "WF-14").
  final String targetWireframe;
}

/// Represents one of the 7 platform skill categories defined in
/// SkillHer_System_Design_Document.pdf (Pages 2, 8, 10, 11).
class SkillCategory {
  /// Creates an immutable [SkillCategory] instance.
  const SkillCategory({
    required this.id,
    required this.label,
    required this.fullName,
    required this.icon,
    required this.sortOrder,
  });

  /// Firestore document slug ID (e.g., "stitching").
  final String id;

  /// Short chip label displayed in the WF-04 Home Dashboard filter strip.
  final String label;

  /// Full category title used in details, admin console, and dropdowns.
  final String fullName;

  /// Visual icon helping low-literacy users recognize each skill quickly.
  final IconData icon;

  /// Display order (1 to 7) matching the Firestore `sortOrder` field.
  final int sortOrder;
}

/// Represents a summarized service card shown in the Featured Services
/// section of WF-04 (backed by `services/{serviceId}` in Firestore).
class ServiceSummary {
  /// Creates an immutable [ServiceSummary] card model.
  const ServiceSummary({
    required this.id,
    required this.title,
    required this.providerName,
    required this.categoryId,
    required this.categoryLabel,
    required this.priceMinPkr,
    required this.pricingUnit,
    required this.deliveryMode,
    required this.ratingAvg,
    required this.previewTag,
    required this.icon,
  });

  /// Unique service document ID (e.g., `svc_1042`).
  final String id;

  /// Short service title shown on the Home card.
  final String title;

  /// Denormalized woman service provider name.
  final String providerName;

  /// Category slug reference (must belong to the 7 allowed categories).
  final String categoryId;

  /// Human-readable category badge label.
  final String categoryLabel;

  /// Starting indicative price in Pakistani Rupees (PKR).
  final int priceMinPkr;

  /// Pricing unit suffix (e.g., "per suit", "mo", "job").
  final String pricingUnit;

  /// Delivery mode (`Remote`, `Home / Local`, or `Local`).
  final String deliveryMode;

  /// Average customer rating from 0.0 to 5.0.
  final double ratingAvg;

  /// Placeholder preview label matching WF-04 thumbnail placeholders.
  final String previewTag;

  /// Category/service visual icon for the card header placeholder.
  final IconData icon;
}

/// Represents a tutorial item shown in Popular Tutorials on WF-04
/// (backed by `tutorials/{tutorialId}` in Firestore).
class TutorialSummary {
  /// Creates an immutable [TutorialSummary] model.
  const TutorialSummary({
    required this.id,
    required this.title,
    required this.teacherName,
    required this.categoryId,
    required this.categoryLabel,
    required this.durationLabel,
    required this.resourceType,
    required this.level,
  });

  /// Unique tutorial document ID (e.g., `tut_305`).
  final String id;

  /// Course or tutorial title.
  final String title;

  /// Denormalized teacher/mentor name.
  final String teacherName;

  /// Category slug reference (Cooking strictly excluded).
  final String categoryId;

  /// Display category label.
  final String categoryLabel;

  /// Duration or page length text (e.g., "28 mins", "18 pg").
  final String durationLabel;

  /// Resource format: `Video` or `PDF`.
  final String resourceType;

  /// Difficulty level: `Beginner`, `Intermediate`, or `Advanced`.
  final String level;
}

/// Holds the SRS-validated category allow-list, role actions, and sample data.
class SkillHerHomeData {
  SkillHerHomeData._();

  /// Explicitly blocked keywords per SRS Scope Rule (Pages 2, 6, 8, 10, 14).
  static const List<String> excludedKeywords = <String>[
    'cooking',
    'recipe',
    'baking',
  ];

  /// Validates that a category slug or name is NOT in the excluded Cooking list.
  static bool isCategoryAllowed(String value) {
    final normalized = value.trim().toLowerCase();
    for (final blocked in excludedKeywords) {
      if (normalized.contains(blocked)) {
        return false;
      }
    }
    return true;
  }

  /// Returns 2 role-specific dashboard shortcuts for the active [SkillHerRole].
  static List<RoleQuickAction> quickActionsForRole(SkillHerRole role) {
    switch (role) {
      case SkillHerRole.provider:
        return const <RoleQuickAction>[
          RoleQuickAction(
            title: '+ Post Service',
            subtitle: 'Create listing (WF-13)',
            icon: Icons.add_business_outlined,
            accentColor: Color(0xFFB44D6B),
            targetWireframe: 'WF-13',
          ),
          RoleQuickAction(
            title: 'Service Requests',
            subtitle: '2 Pending orders (WF-10)',
            icon: Icons.inbox_outlined,
            accentColor: Color(0xFF142F4C),
            targetWireframe: 'WF-10',
          ),
        ];
      case SkillHerRole.learner:
        return const <RoleQuickAction>[
          RoleQuickAction(
            title: 'Find Tutors',
            subtitle: 'Verified mentors (WF-06)',
            icon: Icons.school_outlined,
            accentColor: Color(0xFF2A7F8E),
            targetWireframe: 'WF-06',
          ),
          RoleQuickAction(
            title: 'Saved Guides',
            subtitle: 'Bookmarked items (WF-05)',
            icon: Icons.bookmarks_outlined,
            accentColor: Color(0xFF142F4C),
            targetWireframe: 'WF-05',
          ),
        ];
      case SkillHerRole.teacher:
        return const <RoleQuickAction>[
          RoleQuickAction(
            title: '+ Publish Tutorial',
            subtitle: 'Video or PDF (WF-13)',
            icon: Icons.video_call_outlined,
            accentColor: Color(0xFF2A7F8E),
            targetWireframe: 'WF-13',
          ),
          RoleQuickAction(
            title: 'Learner Q&A Chat',
            subtitle: 'Reply to students (WF-11)',
            icon: Icons.question_answer_outlined,
            accentColor: Color(0xFF142F4C),
            targetWireframe: 'WF-11',
          ),
        ];
      case SkillHerRole.customer:
        return const <RoleQuickAction>[
          RoleQuickAction(
            title: 'Explore Services',
            subtitle: 'Open to M / F (WF-07)',
            icon: Icons.storefront_outlined,
            accentColor: Color(0xFFB44D6B),
            targetWireframe: 'WF-07',
          ),
          RoleQuickAction(
            title: 'Sent Requests',
            subtitle: 'Track live status (WF-10)',
            icon: Icons.track_changes_outlined,
            accentColor: Color(0xFF2A7F8E),
            targetWireframe: 'WF-10',
          ),
        ];
      case SkillHerRole.admin:
        return const <RoleQuickAction>[
          RoleQuickAction(
            title: 'Moderation Queue',
            subtitle: '2 Pending approvals (WF-14)',
            icon: Icons.verified_user_outlined,
            accentColor: Color(0xFF142F4C),
            targetWireframe: 'WF-14',
          ),
          RoleQuickAction(
            title: 'Manage Categories',
            subtitle: '7 Allowed • No Cooking (WF-15)',
            icon: Icons.rule_folder_outlined,
            accentColor: Color(0xFFB44D6B),
            targetWireframe: 'WF-15',
          ),
        ];
    }
  }

  /// The 7 allowed SkillHer categories in exact SRS display order (Page 11).
  static const List<SkillCategory> allowedCategories = <SkillCategory>[
    SkillCategory(
      id: 'stitching',
      label: 'Stitching',
      fullName: 'Stitching',
      icon: Icons.content_cut_rounded,
      sortOrder: 1,
    ),
    SkillCategory(
      id: 'makeup-beauty',
      label: 'Makeup',
      fullName: 'Makeup & Beauty',
      icon: Icons.face_retouching_natural_rounded,
      sortOrder: 2,
    ),
    SkillCategory(
      id: 'graphic-design',
      label: 'Graphic Design',
      fullName: 'Graphic Design',
      icon: Icons.palette_outlined,
      sortOrder: 3,
    ),
    SkillCategory(
      id: 'content-writing',
      label: 'Writing',
      fullName: 'Content Writing',
      icon: Icons.edit_note_rounded,
      sortOrder: 4,
    ),
    SkillCategory(
      id: 'digital-marketing',
      label: 'Marketing',
      fullName: 'Digital Marketing',
      icon: Icons.campaign_outlined,
      sortOrder: 5,
    ),
    SkillCategory(
      id: 'web-development',
      label: 'Web Dev',
      fullName: 'Web Development',
      icon: Icons.code_rounded,
      sortOrder: 6,
    ),
    SkillCategory(
      id: 'freelancing',
      label: 'Freelancing',
      fullName: 'Freelancing Skills',
      icon: Icons.work_outline_rounded,
      sortOrder: 7,
    ),
  ];

  /// Sample active services matching WF-04 (Page 11), WF-07 (Page 12), and Page 10 JSON.
  /// Replace with a Firestore stream (`services` where `status == 'active'`).
  static const List<ServiceSummary> featuredServices = <ServiceSummary>[
    ServiceSummary(
      id: 'svc_1042',
      title: 'Custom Stitching',
      providerName: 'Ayesha Younas',
      categoryId: 'stitching',
      categoryLabel: 'Stitching',
      priceMinPkr: 1800,
      pricingUnit: 'per suit',
      deliveryMode: 'Home / Local',
      ratingAvg: 4.8,
      previewTag: 'Bridal Suit',
      icon: Icons.checkroom_outlined,
    ),
    ServiceSummary(
      id: 'svc_1043',
      title: 'Logo & Brand Kit',
      providerName: 'Sara Khan',
      categoryId: 'graphic-design',
      categoryLabel: 'Graphic Design',
      priceMinPkr: 3500,
      pricingUnit: 'per kit',
      deliveryMode: 'Remote',
      ratingAvg: 4.9,
      previewTag: 'Logo Sample',
      icon: Icons.brush_outlined,
    ),
    ServiceSummary(
      id: 'svc_1044',
      title: 'Social Media Management',
      providerName: 'Muskan Umar',
      categoryId: 'digital-marketing',
      categoryLabel: 'Marketing',
      priceMinPkr: 8000,
      pricingUnit: 'mo',
      deliveryMode: 'Remote',
      ratingAvg: 4.9,
      previewTag: 'Social Kit',
      icon: Icons.trending_up_rounded,
    ),
    ServiceSummary(
      id: 'svc_1045',
      title: 'Blog & SEO Copywriting',
      providerName: 'Kiran Shehbaz',
      categoryId: 'content-writing',
      categoryLabel: 'Writing',
      priceMinPkr: 1500,
      pricingUnit: 'job',
      deliveryMode: 'Remote',
      ratingAvg: 4.7,
      previewTag: 'SEO Article',
      icon: Icons.article_outlined,
    ),
    ServiceSummary(
      id: 'svc_1046',
      title: 'Bridal & Party Makeup',
      providerName: 'Hira M.',
      categoryId: 'makeup-beauty',
      categoryLabel: 'Makeup',
      priceMinPkr: 4000,
      pricingUnit: 'session',
      deliveryMode: 'Home / Local',
      ratingAvg: 4.8,
      previewTag: 'Makeup Look',
      icon: Icons.auto_awesome_outlined,
    ),
    ServiceSummary(
      id: 'svc_1047',
      title: 'Responsive Landing Page',
      providerName: 'Wajiha Younas',
      categoryId: 'web-development',
      categoryLabel: 'Web Dev',
      priceMinPkr: 6500,
      pricingUnit: 'project',
      deliveryMode: 'Remote',
      ratingAvg: 4.9,
      previewTag: 'Web UI',
      icon: Icons.web_outlined,
    ),
    ServiceSummary(
      id: 'svc_1048',
      title: 'Fiverr & Upwork Profile Setup',
      providerName: 'Sara Khan',
      categoryId: 'freelancing',
      categoryLabel: 'Freelancing',
      priceMinPkr: 2000,
      pricingUnit: 'setup',
      deliveryMode: 'Remote',
      ratingAvg: 4.8,
      previewTag: 'Gig Audit',
      icon: Icons.laptop_mac_outlined,
    ),
  ];

  /// Sample active tutorials matching WF-04 (Page 11) and WF-05 (Page 12).
  /// Replace with a Firestore stream (`tutorials` where `status == 'active'`).
  static const List<TutorialSummary> popularTutorials = <TutorialSummary>[
    TutorialSummary(
      id: 'tut_305',
      title: 'Canva for Freelancers',
      teacherName: 'Hina B.',
      categoryId: 'graphic-design',
      categoryLabel: 'Graphic Design',
      durationLabel: '28 mins',
      resourceType: 'Video',
      level: 'Beginner',
    ),
    TutorialSummary(
      id: 'tut_306',
      title: 'Cutting & Collar Stitching',
      teacherName: 'Ayesha Younas',
      categoryId: 'stitching',
      categoryLabel: 'Stitching',
      durationLabel: '26 mins',
      resourceType: 'Video',
      level: 'Beginner',
    ),
    TutorialSummary(
      id: 'tut_307',
      title: 'SEO Content Writing Kit',
      teacherName: 'Kiran Shehbaz',
      categoryId: 'content-writing',
      categoryLabel: 'Writing',
      durationLabel: '18 pg',
      resourceType: 'PDF',
      level: 'Beginner',
    ),
    TutorialSummary(
      id: 'tut_308',
      title: 'Flutter Basics for Women',
      teacherName: 'Wajiha Younas',
      categoryId: 'web-development',
      categoryLabel: 'Web Dev',
      durationLabel: '45 mins',
      resourceType: 'Video',
      level: 'Intermediate',
    ),
    TutorialSummary(
      id: 'tut_309',
      title: 'Bridal Mehndi & Makeup Basics',
      teacherName: 'Ms. Sara Khan',
      categoryId: 'makeup-beauty',
      categoryLabel: 'Makeup',
      durationLabel: '32 mins',
      resourceType: 'Video',
      level: 'Beginner',
    ),
    TutorialSummary(
      id: 'tut_310',
      title: 'Instagram Growth for Small Shops',
      teacherName: 'Muskan Umar',
      categoryId: 'digital-marketing',
      categoryLabel: 'Marketing',
      durationLabel: '22 mins',
      resourceType: 'Video',
      level: 'Beginner',
    ),
    TutorialSummary(
      id: 'tut_311',
      title: 'Fiverr Gig Checklist',
      teacherName: 'Sara Khan',
      categoryId: 'freelancing',
      categoryLabel: 'Freelancing',
      durationLabel: '12 pg',
      resourceType: 'PDF',
      level: 'Beginner',
    ),
  ];
}

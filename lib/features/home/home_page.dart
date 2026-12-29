import 'package:flutter/material.dart';

import '../../core/hci/skillher_hci.dart';
import '../../core/models/skillher_models.dart';
import '../../core/state/skillher_app_state.dart';
import '../../widgets/skillher_scope.dart';
import '../admin/admin_console_page.dart';
import '../auth/login_page.dart';
import '../chat/chat_list_page.dart';
import '../create/create_listing_page.dart';
import '../learn/learn_page.dart';
import '../notifications/notifications_page.dart';
import '../profile/profile_page.dart';
import '../requests/service_requests_page.dart';
import '../services/service_detail_page.dart';
import '../services/services_marketplace_page.dart';
import 'models/home_models.dart';

/// Convenient alias so [HomePage] can also be referenced as [HomeDashboard] (WF-04).
typedef HomeDashboard = HomePage;

/// Soft pink and purple color palette crafted for the women-centered Home Dashboard.
class _WomenTheme {
  _WomenTheme._();

  // Gentle blush-to-lavender background gradient colors.
  static const Color bgTop = Color(0xFFFFF5F9);
  static const Color bgBottom = Color(0xFFF6F0FF);

  // Core feminine purple and soft pink brand accents.
  static const Color deepPurple = Color(0xFF5B2D90);
  static const Color purple = Color(0xFF7C3AED);
  static const Color pink = Color(0xFFEC4899);
  static const Color deepPink = Color(0xFFDB2777);

  // Elevated card surfaces, pastel tints, and readable text tones.
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color softPink = Color(0xFFFCE7F3);
  static const Color softPurple = Color(0xFFF3E8FF);
  static const Color softBorder = Color(0xFFF1D4EA);
  static const Color mutedText = Color(0xFF7A688A);

  // Shared rounded corner radii and soft lavender-pink card shadow.
  static const double cardRadius = 18.0;
  static const double innerRadius = 14.0;
  static const List<BoxShadow> cardShadows = <BoxShadow>[
    BoxShadow(
      color: Color(0x168B5CF6),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
    BoxShadow(
      color: Color(0x0FEC4899),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];
}

/// WF-04 Adaptive Home Dashboard & 5-Tab Navigation Shell aligned with
/// SkillHer_System_Design_Document.pdf (Pages 3, 6, 11, 12, 13, and 14).
class HomePage extends StatefulWidget {
  /// Creates the [HomePage] / [HomeDashboard] screen.
  const HomePage({
    super.key,
    this.userEmail = 'ayesha@skillher.pk',
    this.userName,
    this.initialRole = SkillHerRole.provider,
    this.availableRoles = SkillHerRole.values,
    this.initialIsUrdu = false,
    this.onLanguageChanged,
  });

  final String userEmail;
  final String? userName;
  final SkillHerRole initialRole;
  final List<SkillHerRole> availableRoles;
  final bool initialIsUrdu;
  final ValueChanged<bool>? onLanguageChanged;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Tracks the active tab in the 5-tab Bottom Navigation Shell (0 = Home).
  int _selectedTabIndex = 0;

  // Fallback local state when HomePage is mounted standalone outside SkillHerScope.
  SkillHerAppState? _ownedState;

  // Tracks the active category slug filter; null means all 7 categories shown.
  String? _selectedCategoryId;

  // Optional delivery mode filter ('Remote' or 'Home / Local'); null = All.
  String? _selectedDeliveryMode;

  // Controls the dashboard search field.
  final TextEditingController _searchController = TextEditingController();

  // Lowercase query string used for real-time service and tutorial filtering.
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SkillHerScope.maybeOf(context) == null && _ownedState == null) {
      _ownedState = SkillHerAppState()
        ..switchActiveRole(widget.initialRole)
        ..setLanguage(widget.initialIsUrdu);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _ownedState?.dispose();
    super.dispose();
  }

  SkillHerAppState get _appState =>
      SkillHerScope.maybeOf(context) ?? _ownedState!;

  /// Switches between English (LTR) and Urdu (RTL) across the dashboard.
  void _setLanguage(bool useUrdu) {
    setState(() {
      _appState.setLanguage(useUrdu);
    });
    widget.onLanguageChanged?.call(useUrdu);
  }

  /// Extracts a clean first name from state/widget props.
  String get _displayName {
    final explicitName = widget.userName?.trim();
    if (explicitName != null && explicitName.isNotEmpty) {
      return explicitName;
    }

    final scoped = SkillHerScope.maybeOf(context);
    if (scoped != null && scoped.isLoggedIn) {
      return scoped.currentUser.firstName;
    }

    final emailPrefix = widget.userEmail.split('@').first.trim();
    if (emailPrefix.isEmpty) return 'Ayesha';

    final firstSegment = emailPrefix.split(RegExp(r'[._\-]')).first;
    if (firstSegment.isEmpty) return 'Ayesha';

    return firstSegment[0].toUpperCase() + firstSegment.substring(1);
  }

  /// Formats integer PKR prices with comma grouping (e.g., 1800 -> "1,800").
  String _formatPkr(int amount) {
    final digits = amount.toString();
    if (digits.length <= 3) return digits;
    final splitIndex = digits.length - 3;
    return '${digits.substring(0, splitIndex)},${digits.substring(splitIndex)}';
  }

  /// Maps each of the 7 SRS categories to a distinct pastel circle & icon color.
  ({Color circleBg, Color iconColor}) _categoryCircleColors(String categoryId) {
    switch (categoryId) {
      case 'stitching':
        return (
          circleBg: const Color(0xFFFCE7F3),
          iconColor: const Color(0xFFDB2777),
        );
      case 'makeup-beauty':
        return (
          circleBg: const Color(0xFFF3E8FF),
          iconColor: const Color(0xFF7C3AED),
        );
      case 'graphic-design':
        return (
          circleBg: const Color(0xFFFFE4EC),
          iconColor: const Color(0xFFE11D48),
        );
      case 'content-writing':
        return (
          circleBg: const Color(0xFFEDE9FE),
          iconColor: const Color(0xFF6D28D9),
        );
      case 'digital-marketing':
        return (
          circleBg: const Color(0xFFFAE8FF),
          iconColor: const Color(0xFFA21CAF),
        );
      case 'web-development':
        return (
          circleBg: const Color(0xFFFDF2F8),
          iconColor: const Color(0xFFBE185D),
        );
      default:
        return (
          circleBg: const Color(0xFFF5F3FF),
          iconColor: const Color(0xFF5B2D90),
        );
    }
  }

  /// Returns active services matching category, delivery mode, and search query.
  List<ServiceListing> get _filteredServices {
    return _appState.activeServices.where((service) {
      final matchesCategory =
          _selectedCategoryId == null || service.categoryId == _selectedCategoryId;
      final matchesDelivery = _selectedDeliveryMode == null ||
          service.deliveryMode == _selectedDeliveryMode;
      final matchesQuery = _searchQuery.isEmpty ||
          service.title.toLowerCase().contains(_searchQuery) ||
          service.providerName.toLowerCase().contains(_searchQuery) ||
          service.categoryLabel.toLowerCase().contains(_searchQuery);
      return matchesCategory && matchesDelivery && matchesQuery;
    }).toList();
  }

  /// Returns active tutorials matching category and search query.
  List<TutorialItem> get _filteredTutorials {
    return _appState.activeTutorials.where((tutorial) {
      final matchesCategory =
          _selectedCategoryId == null || tutorial.categoryId == _selectedCategoryId;
      final matchesQuery = _searchQuery.isEmpty ||
          tutorial.title.toLowerCase().contains(_searchQuery) ||
          tutorial.teacherName.toLowerCase().contains(_searchQuery) ||
          tutorial.categoryLabel.toLowerCase().contains(_searchQuery);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  /// Toggles a category filter chip; tapping the selected chip clears it.
  void _toggleCategory(String categoryId) {
    setState(() {
      _selectedCategoryId =
          _selectedCategoryId == categoryId ? null : categoryId;
    });
  }

  /// Resets search text, category filter, and delivery filter back to defaults.
  void _resetFilters() {
    setState(() {
      _selectedCategoryId = null;
      _selectedDeliveryMode = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  /// Toggles bookmark state on a tutorial and informs the user.
  void _toggleBookmark(TutorialItem tutorial) {
    setState(() {
      _appState.toggleTutorialBookmark(tutorial.tutorialId);
    });
    final isSaved = _appState.isTutorialBookmarked(tutorial.tutorialId);
    _showSnackBar(
      isSaved
          ? '"${tutorial.title}" saved to Bookmarks.'
          : '"${tutorial.title}" removed from Bookmarks.',
    );
  }

  /// Shows a floating Material 3 SnackBar message styled in deep purple.
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: _WomenTheme.deepPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_WomenTheme.innerRadius),
          ),
        ),
      );
  }

  /// Opens the Dual-Role Switcher sheet (Flowchart Page 3: "Select Role / Active Mode").
  void _openRoleSwitcherSheet() {
    final isUrdu = _appState.isUrdu;
    final activeRole = _appState.activeRole;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _WomenTheme.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu ? 'اپنا کردار منتخب کریں' : 'Select Active Role Mode',
                    style: const TextStyle(
                      color: _WomenTheme.deepPurple,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isUrdu
                        ? 'خواتین ایک ہی اکاؤنٹ سے سیکھنے، سکھانے اور سروس دینے کے موڈ بدل سکتی ہیں۔'
                        : 'Women may switch between Learner, Provider, and Teacher without separate accounts (SRS Page 6).',
                    style: const TextStyle(
                      color: _WomenTheme.mutedText,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...widget.availableRoles.map((role) {
                    final isSelected = role == activeRole;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        onTap: () {
                          setState(() => _appState.switchActiveRole(role));
                          Navigator.of(sheetContext).pop();
                          _showSnackBar(
                            'Switched active mode to ${role.label}.',
                          );
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected
                                ? _WomenTheme.pink
                                : _WomenTheme.softBorder,
                          ),
                        ),
                        tileColor: isSelected
                            ? _WomenTheme.softPink
                            : _WomenTheme.softPurple,
                        title: Text(
                          SkillHerStrings.roleLabel(role, isUrdu),
                          style: const TextStyle(
                            color: _WomenTheme.deepPurple,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          role.subtitle,
                          style: const TextStyle(
                            color: _WomenTheme.mutedText,
                            fontSize: 12,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: _WomenTheme.deepPink,
                              )
                            : null,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Opens delivery-mode filter options (Remote vs Home / Local).
  void _openFilterSheet() {
    final isUrdu = _appState.isUrdu;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _WomenTheme.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        const modes = <String?>[null, 'Home / Local', 'Remote'];
        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu
                        ? 'کام کی جگہ کے حساب سے فلٹر کریں'
                        : 'Filter Services by Delivery Mode',
                    style: const TextStyle(
                      color: _WomenTheme.deepPurple,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: modes.map((mode) {
                      final label = mode ?? (isUrdu ? 'تمام' : 'All Modes');
                      final isSelected = _selectedDeliveryMode == mode;
                      return ChoiceChip(
                        selected: isSelected,
                        label: Text(label),
                        selectedColor: _WomenTheme.purple,
                        backgroundColor: _WomenTheme.softPurple,
                        side: const BorderSide(color: _WomenTheme.softBorder),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : _WomenTheme.deepPurple,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedDeliveryMode = mode);
                          Navigator.of(sheetContext).pop();
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Opens the WF-12 Notifications Center screen.
  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationsPage(),
      ),
    );
  }

  /// Opens WF-08 Service Detail & Booking screen.
  void _openServiceDetails(ServiceListing service) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServiceDetailPage(service: service),
      ),
    );
  }

  /// Handles tapping any role-adaptive quick action card.
  void _handleQuickActionTap(RoleQuickAction action) {
    if (action.targetWireframe == 'WF-05' ||
        action.targetWireframe == 'WF-06') {
      setState(() => _selectedTabIndex = 1);
      return;
    }
    if (action.targetWireframe == 'WF-07') {
      setState(() => _selectedTabIndex = 2);
      return;
    }
    if (action.targetWireframe == 'WF-11') {
      setState(() => _selectedTabIndex = 3);
      return;
    }
    if (action.targetWireframe == 'WF-10') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ServiceRequestsPage()),
      );
      return;
    }
    if (action.targetWireframe == 'WF-13') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CreateListingPage(
            initialIsService: _appState.activeRole == SkillHerRole.provider,
          ),
        ),
      );
      return;
    }
    if (action.targetWireframe == 'WF-14' ||
        action.targetWireframe == 'WF-15') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AdminConsolePage(
            onOpenMarketplace: () => Navigator.of(context).pop(),
            onSignOut: _handleSignOut,
          ),
        ),
      );
      return;
    }
  }

  /// Signs out and navigates back to [LoginPage] (WF-02).
  void _handleSignOut() {
    _appState.signOut();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (loginContext) => LoginPage(
          onLoginSuccess: (email) {
            Navigator.of(loginContext).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => HomePage(
                  userEmail: email,
                  initialIsUrdu: _appState.isUrdu,
                  onLanguageChanged: widget.onLanguageChanged,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, _) {
        final isUrdu = _appState.isUrdu;
        final womenTheme = Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: _WomenTheme.purple,
                secondary: _WomenTheme.pink,
                surface: _WomenTheme.bgTop,
              ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: _WomenTheme.purple,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: _WomenTheme.deepPurple,
              backgroundColor: _WomenTheme.cardSurface,
              minimumSize: const Size(double.infinity, 48),
              side: const BorderSide(color: _WomenTheme.softBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );

        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: Theme(
            data: womenTheme,
            child: Scaffold(
              body: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      _WomenTheme.bgTop,
                      _WomenTheme.bgBottom,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: switch (_selectedTabIndex) {
                    0 => _buildHomeDashboard(),
                    1 => const LearnPage(),
                    2 => const ServicesMarketplacePage(),
                    3 => const ChatListPage(),
                    _ => ProfilePage(
                        onSwitchRoleTap: _openRoleSwitcherSheet,
                        onSignOutTap: _handleSignOut,
                      ),
                  },
                ),
              ),
              bottomNavigationBar: Container(
                decoration: const BoxDecoration(
                  color: _WomenTheme.cardSurface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Color(0x148B5CF6),
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(22)),
                  child: NavigationBar(
                    selectedIndex: _selectedTabIndex,
                    backgroundColor: _WomenTheme.cardSurface,
                    indicatorColor: _WomenTheme.softPink,
                    onDestinationSelected: (index) {
                      setState(() => _selectedTabIndex = index);
                    },
                    destinations: <NavigationDestination>[
                      NavigationDestination(
                        icon: const Icon(
                          Icons.home_outlined,
                          color: _WomenTheme.mutedText,
                        ),
                        selectedIcon: const Icon(
                          Icons.home_rounded,
                          color: _WomenTheme.deepPink,
                        ),
                        label: SkillHerStrings.tabHome(isUrdu),
                      ),
                      NavigationDestination(
                        icon: const Icon(
                          Icons.play_circle_outline,
                          color: _WomenTheme.mutedText,
                        ),
                        selectedIcon: const Icon(
                          Icons.play_circle,
                          color: _WomenTheme.purple,
                        ),
                        label: SkillHerStrings.tabLearn(isUrdu),
                      ),
                      NavigationDestination(
                        icon: const Icon(
                          Icons.storefront_outlined,
                          color: _WomenTheme.mutedText,
                        ),
                        selectedIcon: const Icon(
                          Icons.storefront,
                          color: _WomenTheme.deepPink,
                        ),
                        label: SkillHerStrings.tabServices(isUrdu),
                      ),
                      NavigationDestination(
                        icon: const Icon(
                          Icons.chat_bubble_outline,
                          color: _WomenTheme.mutedText,
                        ),
                        selectedIcon: const Icon(
                          Icons.chat_bubble,
                          color: _WomenTheme.purple,
                        ),
                        label: SkillHerStrings.tabChat(isUrdu),
                      ),
                      NavigationDestination(
                        icon: const Icon(
                          Icons.person_outline,
                          color: _WomenTheme.mutedText,
                        ),
                        selectedIcon: const Icon(
                          Icons.person,
                          color: _WomenTheme.deepPurple,
                        ),
                        label: SkillHerStrings.tabProfile(isUrdu),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds the full WF-04 Adaptive Home Dashboard layout.
  Widget _buildHomeDashboard() {
    final isUrdu = _appState.isUrdu;
    final services = _filteredServices;
    final tutorials = _filteredTutorials;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // 1-tap English / Urdu (RTL) language switcher for inclusive HCI.
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SkillHerLanguageToggle(
                isUrdu: isUrdu,
                onChanged: _setLanguage,
                activeColor: _WomenTheme.purple,
                borderColor: _WomenTheme.softBorder,
              ),
            ),
            const SizedBox(height: 10),
            _buildGreetingHeader(),
            const SizedBox(height: 14),
            _buildSearchBar(),
            const SizedBox(height: 14),
            _buildAdaptiveRoleBar(),
            const SizedBox(height: 18),
            _buildCategoriesSection(),
            const SizedBox(height: 18),
            _buildRecommendationBanner(),
            const SizedBox(height: 22),
            _buildSectionHeader(
              title: SkillHerStrings.featuredServices(isUrdu),
              actionLabel: SkillHerStrings.viewAll(isUrdu),
              onActionTap: () => setState(() => _selectedTabIndex = 2),
            ),
            const SizedBox(height: 10),
            _buildFeaturedServicesGrid(services),
            const SizedBox(height: 22),
            _buildSectionHeader(
              title: SkillHerStrings.popularTutorials(isUrdu),
              actionLabel: SkillHerStrings.learnLabel(isUrdu),
              onActionTap: () => setState(() => _selectedTabIndex = 1),
            ),
            const SizedBox(height: 10),
            _buildPopularTutorialsList(tutorials),
          ],
        ),
      ),
    );
  }

  /// Top greeting row with circular profile avatar next to name, role pill, and bell.
  Widget _buildGreetingHeader() {
    final isUrdu = _appState.isUrdu;
    final activeRole = _appState.activeRole;
    final unreadNotifs = _appState.unreadNotificationsCount > 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Circular profile picture ring right next to the user's greeting & name.
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: <Color>[_WomenTheme.pink, _WomenTheme.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: _WomenTheme.cardShadows,
          ),
          child: const CircleAvatar(
            radius: 23,
            backgroundColor: _WomenTheme.softPink,
            child: Icon(
              Icons.face_retouching_natural_rounded,
              color: _WomenTheme.deepPurple,
              size: 24,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                SkillHerStrings.greeting(isUrdu),
                style: const TextStyle(
                  color: _WomenTheme.mutedText,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      _displayName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _WomenTheme.deepPurple,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _openRoleSwitcherSheet,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _WomenTheme.softPink,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _WomenTheme.softBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            SkillHerStrings.roleLabel(activeRole, isUrdu),
                            style: const TextStyle(
                              color: _WomenTheme.deepPink,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 14,
                            color: _WomenTheme.deepPink,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: _WomenTheme.cardSurface,
                shape: BoxShape.circle,
                border: Border.all(color: _WomenTheme.softBorder),
                boxShadow: _WomenTheme.cardShadows,
              ),
              child: IconButton(
                onPressed: _openNotifications,
                tooltip: 'Notifications',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: _WomenTheme.deepPurple,
                ),
              ),
            ),
            if (unreadNotifs)
              Positioned(
                top: 8,
                right: 10,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: _WomenTheme.pink,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _WomenTheme.cardSurface,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Rounded, shadowed search bar for skills, teachers, and services.
  Widget _buildSearchBar() {
    final isUrdu = _appState.isUrdu;
    final hasActiveFilter =
        _searchQuery.isNotEmpty || _selectedDeliveryMode != null;

    return Container(
      decoration: BoxDecoration(
        color: _WomenTheme.cardSurface,
        borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
        border: Border.all(color: _WomenTheme.softBorder),
        boxShadow: _WomenTheme.cardShadows,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() => _searchQuery = value.trim().toLowerCase());
        },
        decoration: InputDecoration(
          hintText: SkillHerStrings.searchHint(isUrdu),
          hintStyle: const TextStyle(color: _WomenTheme.mutedText, fontSize: 14),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: _WomenTheme.purple,
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasActiveFilter)
                IconButton(
                  onPressed: _resetFilters,
                  tooltip: 'Clear filters',
                  icon: const Icon(
                    Icons.close_rounded,
                    color: _WomenTheme.mutedText,
                  ),
                ),
              IconButton(
                onPressed: _openFilterSheet,
                tooltip: 'Delivery mode filter',
                icon: Icon(
                  Icons.tune_rounded,
                  color: _selectedDeliveryMode != null
                      ? _WomenTheme.deepPink
                      : _WomenTheme.deepPurple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds 2 role-adaptive quick-action cards with rounded corners and soft shadows.
  Widget _buildAdaptiveRoleBar() {
    final actions = SkillHerHomeData.quickActionsForRole(_appState.activeRole);

    return Row(
      children: [
        Expanded(
          child: _RoleActionCard(
            action: actions[0],
            isPinkAccent: true,
            onTap: () => _handleQuickActionTap(actions[0]),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _RoleActionCard(
            action: actions[1],
            isPinkAccent: false,
            onTap: () => _handleQuickActionTap(actions[1]),
          ),
        ),
      ],
    );
  }

  /// Builds the "Categories (7)" pills with colored circle icons (no Cooking).
  Widget _buildCategoriesSection() {
    final isUrdu = _appState.isUrdu;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: SkillHerStrings.categoriesTitle(isUrdu),
          actionLabel: _selectedCategoryId == null
              ? SkillHerStrings.seeAll(isUrdu)
              : SkillHerStrings.reset(isUrdu),
          onActionTap: _resetFilters,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: _appState.activeCategories.map((category) {
            final isSelected = _selectedCategoryId == category.id;
            final palette = _categoryCircleColors(category.id);

            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _toggleCategory(category.id),
                borderRadius: BorderRadius.circular(24),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: <Color>[
                              _WomenTheme.purple,
                              _WomenTheme.pink,
                            ],
                          )
                        : null,
                    color: isSelected ? null : _WomenTheme.cardSurface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : _WomenTheme.softBorder,
                    ),
                    boxShadow: _WomenTheme.cardShadows,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0x33FFFFFF)
                              : palette.circleBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isSelected ? Icons.check_rounded : category.icon,
                          size: 16,
                          color: isSelected ? Colors.white : palette.iconColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        SkillHerStrings.categoryLabel(category, isUrdu),
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : _WomenTheme.deepPurple,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Builds the purple-to-pink gradient "OPTIONAL • FOR YOU" banner (UC-11).
  Widget _buildRecommendationBanner() {
    final isUrdu = _appState.isUrdu;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _toggleCategory('stitching');
          _showSnackBar(
            isUrdu
                ? 'سلائی کی تجاویز دکھائی جا رہی ہیں۔'
                : 'Filtered by Stitching — personalized via UC-11 Recommendations.',
          );
        },
        borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[_WomenTheme.deepPurple, _WomenTheme.pink],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
            boxShadow: _WomenTheme.cardShadows,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      SkillHerStrings.optionalForYou(isUrdu),
                      style: const TextStyle(
                        color: Color(0xFFFCE7F3),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      SkillHerStrings.recommendedTitle(isUrdu),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      SkillHerStrings.recommendedSubtitle(isUrdu),
                      style: const TextStyle(
                        color: Color(0xFFF5E9FF),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0x33FFFFFF),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Reusable section title + right-side action link row.
  Widget _buildSectionHeader({
    required String title,
    required String actionLabel,
    required VoidCallback onActionTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _WomenTheme.deepPurple,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton(
          onPressed: onActionTap,
          style: TextButton.styleFrom(
            foregroundColor: _WomenTheme.deepPink,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: const Size(44, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            actionLabel,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  /// Two-column Featured Services grid with rounded corners and soft shadows.
  Widget _buildFeaturedServicesGrid(List<ServiceListing> services) {
    final isUrdu = _appState.isUrdu;

    if (services.isEmpty) {
      return _buildEmptyFilterCard(
        isUrdu
            ? 'کوئی سروس نہیں ملی۔ تمام مہارتیں دیکھنے کے لیے دوبارہ سیٹ دبائیں۔'
            : 'No services match your filter. Tap Reset to view all 7 categories.',
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: services.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final service = services[index];
        final palette = _categoryCircleColors(service.categoryId);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openServiceDetails(service),
            borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _WomenTheme.cardSurface,
                borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
                border: Border.all(color: _WomenTheme.softBorder),
                boxShadow: _WomenTheme.cardShadows,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            palette.circleBg,
                            _WomenTheme.softPurple,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(_WomenTheme.innerRadius),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              service.icon,
                              color: palette.iconColor,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            service.previewTag,
                            style: const TextStyle(
                              color: _WomenTheme.deepPurple,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    service.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _WomenTheme.deepPurple,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${service.providerName} • ${service.deliveryMode}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _WomenTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'PKR ${_formatPkr(service.priceMinPkr)}+ • ★ ${service.ratingAvg}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _WomenTheme.deepPink,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Vertical list of Popular Tutorials cards with soft shadows and rounded corners.
  Widget _buildPopularTutorialsList(List<TutorialItem> tutorials) {
    final isUrdu = _appState.isUrdu;

    if (tutorials.isEmpty) {
      return _buildEmptyFilterCard(
        isUrdu
            ? 'کوئی سبق نہیں ملا۔ دوبارہ سیٹ دبا کر تمام اسباق دیکھیں۔'
            : 'No tutorials match your filter. Tap Reset to see all guides.',
      );
    }

    return Column(
      children: tutorials.map((tutorial) {
        final isBookmarked = _appState.isTutorialBookmarked(tutorial.tutorialId);
        final isPdf = tutorial.resourceType == 'PDF';

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => setState(() => _selectedTabIndex = 1),
              borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _WomenTheme.cardSurface,
                  borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
                  border: Border.all(color: _WomenTheme.softBorder),
                  boxShadow: _WomenTheme.cardShadows,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 68,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isPdf
                            ? _WomenTheme.softPink
                            : _WomenTheme.softPurple,
                        borderRadius: BorderRadius.circular(_WomenTheme.innerRadius),
                      ),
                      child: Icon(
                        isPdf
                            ? Icons.picture_as_pdf_outlined
                            : Icons.play_arrow_rounded,
                        color: isPdf
                            ? _WomenTheme.deepPink
                            : _WomenTheme.purple,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tutorial.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _WomenTheme.deepPurple,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${tutorial.teacherName} • ${tutorial.durationLabel} • ${tutorial.resourceType}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _WomenTheme.mutedText,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _toggleBookmark(tutorial),
                      tooltip:
                          isBookmarked ? 'Remove bookmark' : 'Save tutorial',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isBookmarked
                            ? _WomenTheme.pink
                            : _WomenTheme.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Forgiving empty-state card with an immediate 1-tap Reset button.
  Widget _buildEmptyFilterCard(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _WomenTheme.cardSurface,
        borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
        border: Border.all(color: _WomenTheme.softBorder),
        boxShadow: _WomenTheme.cardShadows,
      ),
      child: Row(
        children: [
          const Icon(Icons.search_off_rounded, color: _WomenTheme.purple),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: _WomenTheme.mutedText,
                fontSize: 12,
              ),
            ),
          ),
          TextButton(
            onPressed: _resetFilters,
            child: Text(
              SkillHerStrings.reset(_appState.isUrdu),
              style: const TextStyle(
                color: _WomenTheme.deepPink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact quick-action card adapting the dashboard to the active user role.
class _RoleActionCard extends StatelessWidget {
  const _RoleActionCard({
    required this.action,
    required this.isPinkAccent,
    required this.onTap,
  });

  final RoleQuickAction action;
  final bool isPinkAccent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final circleColor =
        isPinkAccent ? _WomenTheme.softPink : _WomenTheme.softPurple;
    final iconColor =
        isPinkAccent ? _WomenTheme.deepPink : _WomenTheme.purple;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: _WomenTheme.cardSurface,
            borderRadius: BorderRadius.circular(_WomenTheme.cardRadius),
            border: Border.all(color: _WomenTheme.softBorder),
            boxShadow: _WomenTheme.cardShadows,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  action.icon,
                  color: iconColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      action.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _WomenTheme.deepPurple,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      action.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _WomenTheme.mutedText,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

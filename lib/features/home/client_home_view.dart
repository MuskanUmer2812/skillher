import 'package:flutter/material.dart';

import '../../core/hci/skillher_hci.dart';
import '../../core/models/skillher_models.dart';
import '../../core/state/skillher_app_state.dart';
import '../../core/theme/skillher_theme.dart';
import '../requests/service_requests_page.dart';
import '../services/service_detail_page.dart';
import 'models/home_models.dart';

/// Separate Client / Customer Home Dashboard (`WF-04 Client Mode` + `WF-07`/`WF-08`).
/// Designed for Male & Female clients to discover top verified freelancers,
/// filter all 7 allowed skills (no Cooking), submit bookings, and track orders.
class ClientHomeView extends StatelessWidget {
  const ClientHomeView({
    super.key,
    required this.appState,
    required this.displayName,
    required this.searchController,
    required this.searchQuery,
    required this.selectedCategoryId,
    required this.selectedDeliveryMode,
    required this.filteredServices,
    required this.onLanguageChanged,
    required this.onSearchChanged,
    required this.onResetFilters,
    required this.onOpenFilterSheet,
    required this.onOpenNotifications,
    required this.onOpenRoleSwitcher,
    required this.onToggleCategory,
    required this.onOpenServicesTab,
    required this.onOpenLearnTab,
  });

  final SkillHerAppState appState;
  final String displayName;
  final TextEditingController searchController;
  final String searchQuery;
  final String? selectedCategoryId;
  final String? selectedDeliveryMode;
  final List<ServiceListing> filteredServices;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onOpenFilterSheet;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenRoleSwitcher;
  final ValueChanged<String> onToggleCategory;
  final VoidCallback onOpenServicesTab;
  final VoidCallback onOpenLearnTab;

  String _formatPkr(int amount) {
    final digits = amount.toString();
    if (digits.length <= 3) return digits;
    final splitIndex = digits.length - 3;
    return '${digits.substring(0, splitIndex)},${digits.substring(splitIndex)}';
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = appState.isUrdu;
    final bookings = appState.sentRequests;
    final activeBookings = bookings
        .where(
          (r) =>
              r.status == RequestStatus.pending ||
              r.status == RequestStatus.accepted ||
              r.status == RequestStatus.inProgress,
        )
        .length;
    final verifiedPros = appState.verifiedProviders;
    final savedCount = appState.allTutorials
        .where((t) => appState.isTutorialBookmarked(t.tutorialId))
        .length;
    final hasActiveFilter =
        searchQuery.isNotEmpty || selectedDeliveryMode != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: SkillHerTheme.maxContentWidth(constraints.maxWidth),
            ),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 24 : 16,
                14,
                isWide ? 24 : 16,
                24,
              ),
              children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[SkillHerTheme.teal, SkillHerTheme.indigo],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.shopping_bag_outlined,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isUrdu ? 'کلائنٹ ڈیش بورڈ' : 'CLIENT DASHBOARD',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                ),
                SkillHerLanguageToggle(
                  isUrdu: isUrdu,
                  onChanged: onLanguageChanged,
                  activeColor: SkillHerTheme.teal,
                  borderColor: SkillHerTheme.border,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Client Greeting Header inside crisp executive card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: SkillHerTheme.proCardDecoration(radius: 20),
              child: Row(
                children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: <Color>[SkillHerTheme.teal, SkillHerTheme.indigo],
                    ),
                    boxShadow: SkillHerTheme.elevatedShadow,
                  ),
                  child: const CircleAvatar(
                    radius: 23,
                    backgroundColor: SkillHerTheme.infoSurface,
                    child: Icon(
                      Icons.person_rounded,
                      color: Color(0xFF0F766E),
                      size: 25,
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
                          color: SkillHerTheme.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              displayName,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: SkillHerTheme.navy,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: onOpenRoleSwitcher,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: SkillHerTheme.infoSurface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFF99F6E4),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    SkillHerStrings.roleLabel(
                                      SkillHerRole.customer,
                                      isUrdu,
                                    ),
                                    style: const TextStyle(
                                      color: Color(0xFF0F766E),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 14,
                                    color: Color(0xFF0F766E),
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
                _BellButton(
                  hasUnread: appState.unreadNotificationsCount > 0,
                  onPressed: onOpenNotifications,
                ),
              ],
              ),
            ),
            const SizedBox(height: 14),

            // Search bar tailored for hiring services
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: SkillHerTheme.border),
                boxShadow: SkillHerTheme.elevatedShadow,
              ),
              child: TextField(
                controller: searchController,
                onChanged: (v) => onSearchChanged(v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: isUrdu
                      ? 'ماہرین یا خدمات تلاش کریں...'
                      : 'Search verified providers or services...',
                  hintStyle: const TextStyle(
                    color: SkillHerTheme.textSecondary,
                    fontSize: 14,
                  ),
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
                    color: SkillHerTheme.teal,
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasActiveFilter)
                        IconButton(
                          onPressed: onResetFilters,
                          icon: const Icon(
                            Icons.close_rounded,
                            color: SkillHerTheme.textSecondary,
                          ),
                        ),
                      IconButton(
                        onPressed: onOpenFilterSheet,
                        icon: Icon(
                          Icons.tune_rounded,
                          color: selectedDeliveryMode != null
                              ? SkillHerTheme.teal
                              : SkillHerTheme.navy,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Client KPI Summary Bar
            Row(
              children: [
                Expanded(
                  child: _ClientStatCard(
                    icon: Icons.verified_rounded,
                    value: '${verifiedPros.length}',
                    label: isUrdu ? 'ماہرین' : 'Verified Pros',
                    color: SkillHerTheme.teal,
                    onTap: onOpenServicesTab,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ClientStatCard(
                    icon: Icons.assignment_turned_in_outlined,
                    value: '$activeBookings',
                    label: isUrdu ? 'میری بکنگ' : 'My Bookings',
                    color: SkillHerTheme.indigo,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ServiceRequestsPage(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ClientStatCard(
                    icon: Icons.bookmark_outline_rounded,
                    value: '$savedCount',
                    label: isUrdu ? 'محفوظ' : 'Saved',
                    color: SkillHerTheme.rose,
                    onTap: onOpenLearnTab,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Client Hire & Booking Hero Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[
                    Color(0xFF0F766E),
                    SkillHerTheme.teal,
                    SkillHerTheme.indigo,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: SkillHerTheme.elevatedShadow,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUrdu
                              ? 'قابلِ اعتماد خدمات حاصل کریں'
                              : 'CLIENT WORKSPACE • OPEN TO M / F',
                          style: const TextStyle(
                            color: Color(0xFFCCFBF1),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isUrdu
                              ? 'تصدیق شدہ خواتین ماہرین سے کام کروائیں'
                              : 'Hire Verified SkillHer Professionals',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isUrdu
                              ? 'بغیر کسی رکاوٹ آرڈر بک کریں اور اسٹیٹس دیکھیں'
                              : 'Browse 7 categories, inspect portfolios & track bookings live.',
                          style: const TextStyle(
                            color: Color(0xFFE0E7FF),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: onOpenServicesTab,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: SkillHerTheme.navy,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(isUrdu ? 'خدمات دیکھیں' : 'Browse'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // My Recent Bookings Strip (Client order tracker)
            if (bookings.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isUrdu ? 'میرے حالیہ آرڈرز' : 'My Recent Bookings',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SkillHerTheme.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ServiceRequestsPage(),
                      ),
                    ),
                    child: Text(isUrdu ? 'ٹریک کریں' : 'Track Orders'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: SkillHerTheme.border),
                  boxShadow: SkillHerTheme.elevatedShadow,
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: SkillHerTheme.infoSurface,
                      child: Icon(
                        Icons.local_shipping_outlined,
                        color: SkillHerTheme.teal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bookings.first.serviceTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: SkillHerTheme.navy,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${bookings.first.providerName} • ${bookings.first.preferredDate}',
                            style: const TextStyle(
                              color: SkillHerTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: SkillHerTheme.indigoTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        bookings.first.status.label,
                        style: const TextStyle(
                          color: SkillHerTheme.indigo,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],

            // 7 Allowed Categories with colored circle icons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  SkillHerStrings.categoriesTitle(isUrdu),
                  style: const TextStyle(
                    color: SkillHerTheme.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: onResetFilters,
                  child: Text(
                    selectedCategoryId == null
                        ? SkillHerStrings.seeAll(isUrdu)
                        : SkillHerStrings.reset(isUrdu),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: appState.activeCategories.map((category) {
                final isSelected = selectedCategoryId == category.id;
                final palette = SkillHerTheme.categoryPalette(category.id);

                return InkWell(
                  onTap: () => onToggleCategory(category.id),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: <Color>[
                                SkillHerTheme.teal,
                                SkillHerTheme.indigo,
                              ],
                            )
                          : null,
                      color: isSelected ? null : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : SkillHerTheme.border,
                      ),
                      boxShadow: SkillHerTheme.elevatedShadow,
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
                            color:
                                isSelected ? Colors.white : SkillHerTheme.navy,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Top Verified Providers horizontal strip
            Text(
              isUrdu ? 'ٹاپ تصدیق شدہ ماہرین' : 'Top Verified Freelancers',
              style: const TextStyle(
                color: SkillHerTheme.navy,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: verifiedPros.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, index) {
                  final pro = verifiedPros[index];
                  return InkWell(
                    onTap: onOpenServicesTab,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 164,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: SkillHerTheme.border),
                        boxShadow: SkillHerTheme.elevatedShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: SkillHerTheme.indigo,
                                child: Text(
                                  pro.initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified_rounded,
                                size: 15,
                                color: SkillHerTheme.teal,
                              ),
                              const Spacer(),
                              if (pro.ratingAvg > 0)
                                Text(
                                  '${pro.ratingAvg}★',
                                  style: const TextStyle(
                                    color: SkillHerTheme.amber,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              else
                                const Text(
                                  'Verified',
                                  style: TextStyle(
                                    color: SkillHerTheme.teal,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            pro.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: SkillHerTheme.navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            pro.skills.isNotEmpty
                                ? pro.skills.first
                                : pro.city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: SkillHerTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Hireable Services Grid
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isUrdu ? 'خدمات بُک کریں' : 'Book Trusted Services',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SkillHerTheme.navy,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onOpenServicesTab,
                  child: Text(SkillHerStrings.viewAll(isUrdu)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredServices.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isWide ? 3 : 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: isWide ? 0.96 : 0.78,
              ),
              itemBuilder: (context, index) {
                final service = filteredServices[index];
                final palette =
                    SkillHerTheme.categoryPalette(service.categoryId);
                return InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ServiceDetailPage(service: service),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: SkillHerTheme.border),
                      boxShadow: SkillHerTheme.elevatedShadow,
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
                                  palette.gradStart,
                                  palette.gradEnd,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: palette.circleBg,
                                  child: Icon(
                                    service.icon,
                                    color: palette.iconColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  service.deliveryMode,
                                  style: const TextStyle(
                                    color: SkillHerTheme.navy,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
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
                            color: SkillHerTheme.navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          service.providerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: SkillHerTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          service.ratingAvg > 0
                              ? 'PKR ${_formatPkr(service.priceMinPkr)}+ • ★ ${service.ratingAvg}'
                              : 'PKR ${_formatPkr(service.priceMinPkr)}+ • ${service.orderCount} orders',
                          style: const TextStyle(
                            color: SkillHerTheme.teal,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
          ),
        );
      },
    );
  }
}

class _ClientStatCard extends StatelessWidget {
  const _ClientStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SkillHerTheme.border),
          boxShadow: SkillHerTheme.elevatedShadow,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 19),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: SkillHerTheme.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({
    required this.hasUnread,
    required this.onPressed,
  });

  final bool hasUnread;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: SkillHerTheme.border),
            boxShadow: SkillHerTheme.elevatedShadow,
          ),
          child: IconButton(
            onPressed: onPressed,
            tooltip: 'Notifications',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(
              Icons.notifications_outlined,
              color: SkillHerTheme.navy,
            ),
          ),
        ),
        if (hasUnread)
          Positioned(
            top: 8,
            right: 10,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: SkillHerTheme.rose,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}

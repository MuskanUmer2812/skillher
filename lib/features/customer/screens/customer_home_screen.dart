import 'package:flutter/material.dart';

import '../../service_provider/widgets/provider_common_widgets.dart';
import '../../service_provider/widgets/provider_theme.dart';
import '../models/customer_models.dart';
import '../services/customer_controller.dart';
import '../widgets/customer_common_widgets.dart';
import 'customer_service_detail_screen.dart';

/// Screen 1: Customer Home Screen (Guest Mode supported — no login required to browse).
/// Displays top Search bar, SRS-approved skill categories, Featured & Popular services,
/// and an auth-gated Learn Skills entry card.
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({
    super.key,
    required this.controller,
    required this.onOpenServicesTab,
    required this.onRequireAuth,
    required this.onOpenLearnCourses,
  });

  final CustomerController controller;
  final VoidCallback onOpenServicesTab;
  final Future<bool> Function(String promptMessage) onRequireAuth;
  final VoidCallback onOpenLearnCourses;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'Stitching' => Icons.checkroom_outlined,
      'Makeup' => Icons.face_retouching_natural_outlined,
      'Mehndi' => Icons.spa_outlined,
      'Graphic Design' => Icons.palette_outlined,
      'Tutoring' => Icons.menu_book_outlined,
      'Web Dev' => Icons.code_rounded,
      'Freelancing' => Icons.work_outline_rounded,
      _ => Icons.auto_awesome_outlined,
    };
  }

  void _openServiceDetail(CustomerServiceItem service) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerServiceDetailScreen(
          controller: widget.controller,
          service: service,
          onRequireAuth: widget.onRequireAuth,
        ),
      ),
    );
  }

  void _triggerSearch(String value) {
    widget.controller.setSearchQuery(value);
    widget.onOpenServicesTab();
  }

  Future<void> _handleLearnTap() async {
    if (!widget.controller.isLoggedIn) {
      final loggedIn = await widget.onRequireAuth(
        'Please register or login first to access skill courses and learning materials.',
      );
      if (!loggedIn || !mounted) return;
    }
    widget.onOpenLearnCourses();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        if (ctrl.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final session = ctrl.session;
        final featured = ctrl.featuredServices;
        final popular = ctrl.popularServices;

        return ProviderResponsiveBody(
          child: RefreshIndicator(
            onRefresh: ctrl.initialize,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                // ── Welcome Hero Banner ────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: ProviderTheme.heroGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: ProviderTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              session == null
                                  ? 'Guest Mode • Free Browsing'
                                  : 'Signed In • ${session.genderLabel} Customer',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        session == null
                            ? 'Discover Verified Women Talent'
                            : 'Welcome, ${session.fullName}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        session == null
                            ? 'Browse skill categories freely without registration. Sign in only when you want to book a service or chat.'
                            : 'Browse services, send service requests, and chat directly with verified women providers.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // ── Top Search Bar ─────────────────────────────────
                      TextField(
                        controller: _searchCtrl,
                        onSubmitted: _triggerSearch,
                        style: const TextStyle(
                          color: ProviderTheme.ink,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search Stitching, Mehndi, Tutoring, city...',
                          hintStyle: const TextStyle(
                            color: ProviderTheme.muted,
                            fontSize: 13,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: ProviderTheme.primary,
                          ),
                          suffixIcon: IconButton(
                            tooltip: 'Search services',
                            onPressed: () => _triggerSearch(_searchCtrl.text),
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              color: ProviderTheme.primary,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Browse Categories (7 SRS-Approved Categories) ──────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Categories',
                      style: TextStyle(
                        color: ProviderTheme.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ctrl.resetFilters();
                        widget.onOpenServicesTab();
                      },
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        foregroundColor: ProviderTheme.primary,
                      ),
                      child: const Text('See All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: CustomerSkillCategories.all.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final cat = CustomerSkillCategories.all[index];
                      return InkWell(
                        onTap: () {
                          ctrl.setCategory(cat);
                          widget.onOpenServicesTab();
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 98,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          decoration: ProviderTheme.cardDecoration(radius: 16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: ProviderTheme.primaryTint,
                                child: Icon(
                                  _categoryIcon(cat),
                                  size: 19,
                                  color: ProviderTheme.primary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                cat,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: ProviderTheme.ink,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 22),

                // ── Featured Services ──────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Featured Services',
                      style: TextStyle(
                        color: ProviderTheme.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onOpenServicesTab,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        foregroundColor: ProviderTheme.primary,
                      ),
                      child: const Text('Browse More'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (featured.isEmpty)
                  const ProviderEmptyState(
                    icon: Icons.design_services_outlined,
                    title: 'No featured services yet',
                    subtitle:
                        'Featured services will appear here once providers add services.',
                  )
                else
                  SizedBox(
                    height: 244,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: featured.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final service = featured[index];
                        return CustomerServiceCard(
                          service: service,
                          compactHorizontal: true,
                          onTap: () => _openServiceDetail(service),
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 22),

                // ── Popular Services ───────────────────────────────────────
                const Text(
                  'Popular Services',
                  style: TextStyle(
                    color: ProviderTheme.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                if (popular.isEmpty)
                  const ProviderEmptyState(
                    icon: Icons.star_outline_rounded,
                    title: 'No popular services yet',
                    subtitle:
                        'Popular services will appear here once services are added.',
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 720 ? 3 : 1;
                      if (cols == 1) {
                        return Column(
                          children: popular
                              .map(
                                (s) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: CustomerServiceCard(
                                    service: s,
                                    onTap: () => _openServiceDetail(s),
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      }
                      final itemWidth = (constraints.maxWidth - 24) / 3;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: popular
                            .map(
                              (s) => SizedBox(
                                width: itemWidth,
                                child: CustomerServiceCard(
                                  service: s,
                                  onTap: () => _openServiceDetail(s),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),

                const SizedBox(height: 16),

                // ── Auth-Gated Learning Prompt Card ────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: ProviderTheme.cardDecoration(radius: 18),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: ProviderTheme.primaryTint,
                        child: Icon(
                          Icons.school_outlined,
                          color: ProviderTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Learn Skills Online',
                              style: TextStyle(
                                color: ProviderTheme.ink,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              session == null
                                  ? 'Registration required to access courses and video lessons.'
                                  : 'Open tutorials and live workshops from women teachers.',
                              style: const TextStyle(
                                color: ProviderTheme.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: _handleLearnTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: ProviderTheme.primary,
                          minimumSize: const Size(0, 40),
                        ),
                        child: const Text('Learn'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

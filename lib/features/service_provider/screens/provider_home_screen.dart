import 'package:flutter/material.dart';

import '../models/provider_models.dart';
import '../services/provider_controller.dart';
import '../widgets/provider_common_widgets.dart';
import '../widgets/provider_theme.dart';
import 'provider_request_detail_screen.dart';
import 'provider_service_form_screen.dart';

/// 1. Service Provider Dashboard (Home) showing KPIs, profile header, and quick actions.
class ProviderHomeScreen extends StatelessWidget {
  const ProviderHomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
    this.onOpenEditProfile,
  });

  final ServiceProviderController controller;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback? onOpenEditProfile;

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final pendingList =
        controller.requestsForTab(OrderLifecycleStatus.pending);

    return ProviderResponsiveBody(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          return RefreshIndicator(
            onRefresh: controller.initialize,
            color: ProviderTheme.berry,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 24 : 16,
                16,
                isWide ? 24 : 16,
                24,
              ),
              children: [
                // Provider Hero Card (Name, Picture, Rating, Completion)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: ProviderTheme.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: ProviderTheme.cardShadow,
                  ),
                  child: Row(
                    children: [
                      _ProviderAvatarBadge(profile: profile),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'SERVICE PROVIDER PORTAL',
                              style: TextStyle(
                                color: Color(0xFFE0E7FF),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              profile.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: Colors.white,
                                        size: 15,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${profile.rating.toStringAsFixed(1)} (${profile.ratingCount})',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${profile.city.isEmpty ? "Location not set" : profile.city} • ${profile.completionPercentage}% Profile',
                                  style: const TextStyle(
                                    color: Color(0xFFE0E7FF),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Stats Grid: Total Services, Pending Requests, Active Orders, Completed Orders
                const Text(
                  'Business Overview',
                  style: TextStyle(
                    color: ProviderTheme.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isWide ? 4 : 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: isWide ? 1.45 : 1.55,
                  children: [
                    _KpiStatCard(
                      icon: Icons.design_services_outlined,
                      value: '${controller.totalServicesCount}',
                      label: 'Total Services',
                      accent: ProviderTheme.berry,
                      tint: ProviderTheme.roseTint,
                      onTap: () => onNavigateTab(1),
                    ),
                    _KpiStatCard(
                      icon: Icons.mark_email_unread_outlined,
                      value: '${controller.pendingRequestsCount}',
                      label: 'Pending Requests',
                      accent: ProviderTheme.amber,
                      tint: ProviderTheme.amberTint,
                      onTap: () => onNavigateTab(2),
                    ),
                    _KpiStatCard(
                      icon: Icons.work_history_outlined,
                      value: '${controller.activeOrdersCount}',
                      label: 'Active Orders',
                      accent: ProviderTheme.orchid,
                      tint: ProviderTheme.orchidTint,
                      onTap: () => onNavigateTab(2),
                    ),
                    _KpiStatCard(
                      icon: Icons.task_alt_rounded,
                      value: '${controller.completedOrdersCount}',
                      label: 'Completed Orders',
                      accent: ProviderTheme.primary,
                      tint: ProviderTheme.primaryTint,
                      onTap: () => onNavigateTab(2),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Quick Buttons: Add Service, View Requests, Messages, Edit Profile
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    color: ProviderTheme.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isWide ? 4 : 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: isWide ? 2.4 : 2.55,
                  children: [
                    _QuickActionButton(
                      icon: Icons.add_circle_outline_rounded,
                      label: 'Add Service',
                      accent: ProviderTheme.berry,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProviderServiceFormScreen(
                              controller: controller,
                            ),
                          ),
                        );
                      },
                    ),
                    _QuickActionButton(
                      icon: Icons.inbox_outlined,
                      label: 'View Requests',
                      accent: ProviderTheme.amber,
                      onTap: () => onNavigateTab(2),
                    ),
                    _QuickActionButton(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Messages',
                      accent: ProviderTheme.teal,
                      onTap: () => onNavigateTab(3),
                    ),
                    _QuickActionButton(
                      icon: Icons.edit_outlined,
                      label: 'Edit Profile',
                      accent: ProviderTheme.orchid,
                      onTap: onOpenEditProfile ?? () => onNavigateTab(4),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Recent Incoming Requests Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Recent Pending Requests',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ProviderTheme.ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => onNavigateTab(2),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 36),
                      ),
                      child: const Text('See All'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (pendingList.isEmpty)
                  const ProviderEmptyState(
                    icon: Icons.inbox_outlined,
                    title: 'No pending requests right now',
                    subtitle:
                        'New customer service requests will show up here for your approval.',
                  )
                else
                  ...pendingList.take(3).map(
                        (req) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ProviderRequestDetailScreen(
                                    controller: controller,
                                    requestId: req.requestId,
                                    onOpenChatThread: (_) => onNavigateTab(3),
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: ProviderTheme.cardDecoration(),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: ProviderTheme.roseTint,
                                    child: Text(
                                      req.customerInitials,
                                      style: const TextStyle(
                                        color: ProviderTheme.berry,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          req.serviceTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: ProviderTheme.ink,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${req.customerName} • ${req.dateLabel} • PKR ${req.budgetPkr}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: ProviderTheme.muted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ProviderStatusBadge.forOrder(req.status),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProviderAvatarBadge extends StatelessWidget {
  const _ProviderAvatarBadge({required this.profile});

  final ProviderProfile profile;

  @override
  Widget build(BuildContext context) {
    final imageUrl = profile.profileImage?.imageUrl;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.25),
      ),
      child: CircleAvatar(
        radius: 30,
        backgroundColor: Colors.white,
        backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
            ? NetworkImage(imageUrl)
            : null,
        child: (imageUrl == null || imageUrl.isEmpty)
            ? Text(
                profile.initials,
                style: const TextStyle(
                  color: ProviderTheme.berry,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              )
            : null,
      ),
    );
  }
}

class _KpiStatCard extends StatelessWidget {
  const _KpiStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: ProviderTheme.cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: tint,
                  child: Icon(icon, color: accent, size: 18),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: ProviderTheme.ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ProviderTheme.muted,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: ProviderTheme.cardDecoration(radius: 16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: accent.withValues(alpha: 0.12),
              child: Icon(icon, color: accent, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ProviderTheme.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

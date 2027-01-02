import 'package:flutter/material.dart';

import '../../../core/models/skillher_models.dart';
import '../services/admin_controller.dart';
import '../widgets/admin_theme.dart';

/// 1. Admin Dashboard screen showing Platform KPIs, Working Women directory,
/// Customers taking services details, Action Queues, and Broadcast alerts (`UC-10`, `WF-14`).
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenUsers,
    required this.onOpenCategories,
    required this.onOpenModerate,
    this.onBackToLogin,
    this.scrollController,
  });

  final AdminController controller;
  final VoidCallback onOpenUsers;
  final VoidCallback onOpenCategories;
  final VoidCallback onOpenModerate;
  final VoidCallback? onBackToLogin;
  final ScrollController? scrollController;

  Future<void> _openBroadcastDialog(BuildContext context) async {
    final result = await showDialog<({String title, String body})>(
      context: context,
      builder: (_) => const _AdminBroadcastDialog(),
    );
    if (result == null || !context.mounted) return;
    final res = controller.sendBroadcast(
      title: result.title,
      body: result.body,
    );
    showAdminSnackBar(context, message: res.message, isError: !res.ok);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (!controller.isAdminAuthorized) {
          return AdminAccessBlockedView(onBackToLogin: onBackToLogin);
        }

        final kpis = controller.kpis;
        final workingWomen = controller.workingWomenUsers;
        final bookings = controller.customerBookings;
        final registeredCustomers = controller.registeredCustomers;

        final kpiItems =
            <({String title, String? caption, int value, IconData icon})>[
          (
            title: 'Total Freelancers',
            caption: 'Women Providers',
            value: kpis.womenProviders,
            icon: Icons.workspace_premium_outlined,
          ),
          (
            title: 'Total Customers',
            caption: 'Customers',
            value: kpis.customers,
            icon: Icons.shopping_bag_outlined,
          ),
          (
            title: 'Working Women',
            caption: 'Active Earners & Mentors',
            value: kpis.workingWomen,
            icon: Icons.verified_outlined,
          ),
          (
            title: 'Total Users',
            caption: null,
            value: kpis.totalUsers,
            icon: Icons.people_outline_rounded,
          ),
          (
            title: 'Total Services',
            caption: null,
            value: kpis.totalServices,
            icon: Icons.design_services_outlined,
          ),
          (
            title: 'Total Tutorials',
            caption: null,
            value: kpis.totalTutorials,
            icon: Icons.school_outlined,
          ),
          (
            title: 'Pending Requests',
            caption: null,
            value: kpis.pendingRequests,
            icon: Icons.pending_actions_outlined,
          ),
          (
            title: 'Completed Orders',
            caption: null,
            value: kpis.completedOrders,
            icon: Icons.task_alt_rounded,
          ),
        ];

        return AdminResponsiveBody(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              // ── Title & Subtitle Header ────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AdminTheme.primary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AdminTheme.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                      child: const Text(
                        'Administrator Portal',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Admin Dashboard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Platform KPIs & Queues',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── KPI Cards Grid ─────────────────────────────────────────
              const Text(
                'Platform KPIs',
                style: TextStyle(
                  color: AdminTheme.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 720 ? 4 : 2;
                  const spacing = 10.0;
                  final tileWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: kpiItems
                        .map(
                          (item) => SizedBox(
                            width: tileWidth,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: AdminTheme.cardDecoration(radius: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: AdminTheme.primaryTint,
                                    child: Icon(
                                      item.icon,
                                      size: 17,
                                      color: AdminTheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${item.value}',
                                    style: const TextStyle(
                                      color: AdminTheme.ink,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AdminTheme.ink,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (item.caption != null) ...[
                                    const SizedBox(height: 1),
                                    Text(
                                      item.caption!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AdminTheme.muted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),

              const SizedBox(height: 22),

              // ── Working Women Directory ────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Working Women (${workingWomen.length})',
                      style: const TextStyle(
                        color: AdminTheme.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onOpenUsers,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 34),
                      foregroundColor: AdminTheme.primary,
                    ),
                    child: const Text('Manage'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (workingWomen.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AdminTheme.cardDecoration(radius: 16),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No active working women yet',
                        style: TextStyle(
                          color: AdminTheme.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'When women register as Service Providers or Teachers, their profiles, skills, and active services will appear here.',
                        style: TextStyle(
                          color: AdminTheme.muted,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...workingWomen.map(
                (woman) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: AdminTheme.cardDecoration(radius: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AdminTheme.primaryTint,
                        child: Text(
                          woman.initials,
                          style: const TextStyle(
                            color: AdminTheme.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    woman.fullName,
                                    style: const TextStyle(
                                      color: AdminTheme.ink,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                AdminStatusPill(
                                  label:
                                      woman.isVerified ? 'Verified' : 'Pending',
                                  isNeutral: !woman.isVerified,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${woman.city} • ${woman.roles.map((r) => r.label).join(' + ')} • ${controller.activeServiceCountForProvider(woman.userId)} active service(s)',
                              style: const TextStyle(
                                color: AdminTheme.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (woman.skills.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: woman.skills
                                    .map(
                                      (skill) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AdminTheme.primaryTint,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          skill,
                                          style: const TextStyle(
                                            color: AdminTheme.primary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Customers Taking Services Details ──────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Customers Taking Services (${bookings.length})',
                      style: const TextStyle(
                        color: AdminTheme.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onOpenModerate,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 34),
                      foregroundColor: AdminTheme.primary,
                    ),
                    child: const Text('Oversee'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (bookings.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AdminTheme.cardDecoration(radius: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No customer service bookings yet',
                        style: TextStyle(
                          color: AdminTheme.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'When a customer requests a service, their profile, city, contact info, and booking details will appear here.',
                        style: TextStyle(
                          color: AdminTheme.muted,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                      if (registeredCustomers.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                        Text(
                          'Registered Customer Accounts (${registeredCustomers.length})',
                          style: const TextStyle(
                            color: AdminTheme.ink,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...registeredCustomers.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '• ${c.fullName} (${c.gender.label}, ${c.city}) • ${c.email}',
                              style: const TextStyle(
                                color: AdminTheme.muted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                )
              else
                ...bookings.map((detail) {
                  final req = detail.request;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: AdminTheme.cardDecoration(radius: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    req.customerName,
                                    style: const TextStyle(
                                      color: AdminTheme.ink,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${detail.customerGenderLabel} • ${detail.customerCity} • ${detail.customerEmail}',
                                    style: const TextStyle(
                                      color: AdminTheme.muted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (detail.customerPhone != null &&
                                      detail.customerPhone!.isNotEmpty)
                                    Text(
                                      'Phone: ${detail.customerPhone}',
                                      style: const TextStyle(
                                        color: AdminTheme.muted,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            AdminStatusPill(
                              label: req.status.label,
                              isDestructive:
                                  req.status == RequestStatus.rejected ||
                                      req.status == RequestStatus.cancelled,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AdminTheme.bg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AdminTheme.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Service: ${req.serviceTitle}',
                                style: const TextStyle(
                                  color: AdminTheme.primaryDark,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Working Woman: ${req.providerName} • ${req.deliveryMode} • Date: ${req.preferredDate}',
                                style: const TextStyle(
                                  color: AdminTheme.muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (req.quotedPricePkr != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Quoted Price: PKR ${req.quotedPricePkr}',
                                  style: const TextStyle(
                                    color: AdminTheme.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                'Note: ${req.requestNote}',
                                style: const TextStyle(
                                  color: AdminTheme.ink,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 20),

              // ── Queues Section ─────────────────────────────────────────
              const Text(
                'Action Queues',
                style: TextStyle(
                  color: AdminTheme.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              _QueueCard(
                icon: Icons.verified_user_outlined,
                title: 'Pending Verifications',
                subtitle: 'Review user identities and verify accounts',
                count: kpis.pendingVerifications,
                onTap: onOpenUsers,
              ),
              const SizedBox(height: 10),
              _QueueCard(
                icon: Icons.rate_review_outlined,
                title: 'Pending Listings',
                subtitle:
                    'Approve or reject pending services & tutorials waiting review',
                count: kpis.pendingListings + kpis.pendingTutorials,
                onTap: onOpenModerate,
              ),
              const SizedBox(height: 10),
              _QueueCard(
                icon: Icons.assignment_late_outlined,
                title: 'Open Requests',
                subtitle: 'Monitor active customer service bookings',
                count: kpis.openRequests,
                onTap: onOpenModerate,
              ),

              const SizedBox(height: 16),

              // ── SRS Platform Broadcast Notification (UC-09 / WF-12) ────
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AdminTheme.cardDecoration(radius: 16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Platform Broadcast Alerts',
                          style: TextStyle(
                            color: AdminTheme.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Send policy notices or skill announcements to all users.',
                          style: TextStyle(
                            color: AdminTheme.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openBroadcastDialog(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminTheme.primary,
                        minimumSize: const Size(0, 40),
                      ),
                      icon: const Icon(Icons.campaign_outlined, size: 18),
                      label: const Text('Send Broadcast'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ── Sequential Workflow Action ─────────────────────────────
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AdminTheme.cardDecoration(radius: 16),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Admin Flow Step 1 of 4',
                      style: TextStyle(
                        color: AdminTheme.muted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: onOpenCategories,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AdminTheme.primary,
                            minimumSize: const Size(0, 42),
                          ),
                          child: const Text('Categories'),
                        ),
                        FilledButton.icon(
                          onPressed: onOpenUsers,
                          style: FilledButton.styleFrom(
                            backgroundColor: AdminTheme.primary,
                            minimumSize: const Size(0, 42),
                          ),
                          icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                          label: const Text('Next: Manage Users & Roles'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QueueCard extends StatelessWidget {
  const _QueueCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: AdminTheme.cardDecoration(radius: 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: AdminTheme.primaryTint,
                child: Icon(icon, color: AdminTheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AdminTheme.ink,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AdminTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AdminStatusPill(label: '$count'),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: AdminTheme.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminBroadcastDialog extends StatefulWidget {
  const _AdminBroadcastDialog();

  @override
  State<_AdminBroadcastDialog> createState() => _AdminBroadcastDialogState();
}

class _AdminBroadcastDialogState extends State<_AdminBroadcastDialog> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Send Platform Broadcast',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Announcement Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _bodyCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Message'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            (title: _titleCtrl.text.trim(), body: _bodyCtrl.text.trim()),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AdminTheme.primary,
            minimumSize: const Size(0, 40),
          ),
          child: const Text('Send'),
        ),
      ],
    );
  }
}

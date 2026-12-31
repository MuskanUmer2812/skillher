import 'package:flutter/material.dart';

import '../../../widgets/skillher_scope.dart';
import '../../service_provider/widgets/provider_common_widgets.dart';
import '../../service_provider/widgets/provider_theme.dart';
import '../services/customer_controller.dart';
import '../widgets/customer_common_widgets.dart';

/// Customer Profile Tab (Login Required).
/// Displays signed-in Customer details (Male or Female), activity stats,
/// Learning shortcut, and Sign Out back to Guest Mode.
class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({
    super.key,
    required this.controller,
    required this.onOpenRequestsTab,
    required this.onOpenLearnCourses,
    required this.onSignedOutToGuest,
  });

  final CustomerController controller;
  final VoidCallback onOpenRequestsTab;
  final VoidCallback onOpenLearnCourses;
  final VoidCallback onSignedOutToGuest;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final session = controller.session;
        if (session == null) {
          return const Center(child: Text('Login required to view profile.'));
        }

        return ProviderResponsiveBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: [
              // ── Identity Card ──────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: ProviderTheme.cardDecoration(radius: 20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: ProviderTheme.primaryTint,
                      child: Text(
                        session.initials,
                        style: const TextStyle(
                          color: ProviderTheme.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      session.fullName,
                      style: const TextStyle(
                        color: ProviderTheme.ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.email,
                      style: const TextStyle(
                        color: ProviderTheme.muted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        _ProfileBadge(
                          icon: Icons.person_outline,
                          label: '${session.genderLabel} Customer',
                        ),
                        _ProfileBadge(
                          icon: Icons.location_on_outlined,
                          label: session.city,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ── Summary Counters ───────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'My Requests',
                      value: '${controller.myRequests.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Accepted Chats',
                      value: '${controller.acceptedChats.length}',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // ── Account Actions ────────────────────────────────────────
              Container(
                decoration: ProviderTheme.cardDecoration(radius: 18),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.assignment_outlined,
                          color: ProviderTheme.primary,
                        ),
                        title: const Text(
                          'Track My Requests',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Pending, Accepted, In Progress, Delivered, Completed',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: onOpenRequestsTab,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.school_outlined,
                          color: ProviderTheme.primary,
                        ),
                        title: const Text(
                          'Learn Women Skills',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Access video tutorials & study guides',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: onOpenLearnCourses,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              OutlinedButton.icon(
                onPressed: () {
                  controller.signOutToGuest();
                  SkillHerScope.maybeOf(context)?.signOut();
                  showCustomerSnackBar(
                    context,
                    message: 'Signed out. Now browsing in Guest Mode.',
                  );
                  onSignedOutToGuest();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: ProviderTheme.crimson,
                  side: const BorderSide(color: ProviderTheme.crimson),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Sign Out (Switch to Guest Mode)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: ProviderTheme.primaryTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: ProviderTheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: ProviderTheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: ProviderTheme.cardDecoration(radius: 16),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: ProviderTheme.primary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: ProviderTheme.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

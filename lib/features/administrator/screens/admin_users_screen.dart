import 'package:flutter/material.dart';

import '../../../core/models/skillher_models.dart';
import '../../home/models/home_models.dart';
import '../models/admin_models.dart';
import '../services/admin_controller.dart';
import '../widgets/admin_theme.dart';

/// 2. Manage Users & Roles screen (`UC-10`, `WF-15`).
/// Lists Freelancers / Working Women and Customers with search, role filtering,
/// Verify / Suspend / Activate controls, and SRS Dual-Role updates.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({
    super.key,
    required this.controller,
    required this.onBackToDashboard,
    required this.onNextToCategories,
    this.onBackToLogin,
  });

  final AdminController controller;
  final VoidCallback onBackToDashboard;
  final VoidCallback onNextToCategories;
  final VoidCallback? onBackToLogin;

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl =
        TextEditingController(text: widget.controller.userSearchQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openRoleEditor(SkillHerUser user) async {
    final selected = await showDialog<List<SkillHerRole>>(
      context: context,
      builder: (_) => _UserRolesDialog(user: user),
    );
    if (selected == null || !mounted) return;
    final msg = widget.controller.updateUserRoles(user, selected);
    showAdminSnackBar(context, message: msg);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (!widget.controller.isAdminAuthorized) {
          return AdminAccessBlockedView(onBackToLogin: widget.onBackToLogin);
        }

        final ctrl = widget.controller;
        final users = ctrl.filteredUsers;

        return AdminResponsiveBody(
          child: Column(
            children: [
              // ── Search & Role Filter Card ──────────────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                padding: const EdgeInsets.all(14),
                decoration: AdminTheme.cardDecoration(radius: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manage Users & Roles',
                      style: TextStyle(
                        color: AdminTheme.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _searchCtrl,
                      onChanged: ctrl.setUserSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'Search users by name, city, or email...',
                        hintStyle: const TextStyle(
                          color: AdminTheme.muted,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AdminTheme.primary,
                          size: 20,
                        ),
                        suffixIcon: ctrl.userSearchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  ctrl.setUserSearchQuery('');
                                },
                                icon: const Icon(Icons.close, size: 18),
                              )
                            : null,
                        filled: true,
                        fillColor: AdminTheme.bg,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AdminTheme.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AdminTheme.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: AdminUserRoleFilter.values.map((filter) {
                        final selected = ctrl.roleFilter == filter;
                        return ChoiceChip(
                          label: Text(filter.label),
                          selected: selected,
                          selectedColor: AdminTheme.primary,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : AdminTheme.ink,
                          ),
                          onSelected: (_) => ctrl.setRoleFilter(filter),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              // ── Users List ─────────────────────────────────────────────
              Expanded(
                child: users.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: AdminTheme.cardDecoration(radius: 18),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.person_search_outlined,
                                  size: 32,
                                  color: AdminTheme.primary,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  ctrl.managedUsers.isEmpty
                                      ? 'No users registered yet'
                                      : 'No matching users found',
                                  style: const TextStyle(
                                    color: AdminTheme.ink,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  ctrl.managedUsers.isEmpty
                                      ? 'Registered freelancers and customers will appear here once they join SkillHer.'
                                      : 'Try adjusting your search or role filter.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AdminTheme.muted,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: users.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          final roleLabel = ctrl.roleDisplayLabel(user);

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: AdminTheme.cardDecoration(radius: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: AdminTheme.primaryTint,
                                      child: Text(
                                        user.initials,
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            user.fullName,
                                            style: const TextStyle(
                                              color: AdminTheme.ink,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '$roleLabel • ${user.city} • ${user.gender.label}',
                                            style: const TextStyle(
                                              color: AdminTheme.muted,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            user.email,
                                            style: const TextStyle(
                                              color: AdminTheme.muted,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    AdminStatusPill(
                                      label: user.isVerified
                                          ? 'Verified'
                                          : 'Pending Verification',
                                      isNeutral: !user.isVerified,
                                    ),
                                    AdminStatusPill(
                                      label:
                                          user.isActive ? 'Active' : 'Suspended',
                                      isDestructive: !user.isActive,
                                    ),
                                    ...user.roles.map(
                                      (r) => AdminStatusPill(
                                        label: r.label,
                                        isNeutral: true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    FilledButton(
                                      onPressed: user.isVerified
                                          ? null
                                          : () {
                                              final msg = ctrl.verifyUser(user);
                                              showAdminSnackBar(
                                                context,
                                                message: msg,
                                              );
                                            },
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AdminTheme.primary,
                                        minimumSize: const Size(0, 38),
                                      ),
                                      child: const Text('Verify'),
                                    ),
                                    OutlinedButton(
                                      onPressed: !user.isActive
                                          ? null
                                          : () {
                                              final msg = ctrl.suspendUser(user);
                                              showAdminSnackBar(
                                                context,
                                                message: msg,
                                                isError: true,
                                              );
                                            },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AdminTheme.crimson,
                                        side: const BorderSide(
                                          color: AdminTheme.crimson,
                                        ),
                                        minimumSize: const Size(0, 38),
                                      ),
                                      child: const Text('Suspend'),
                                    ),
                                    OutlinedButton(
                                      onPressed: user.isActive
                                          ? null
                                          : () {
                                              final msg =
                                                  ctrl.activateUser(user);
                                              showAdminSnackBar(
                                                context,
                                                message: msg,
                                              );
                                            },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AdminTheme.primary,
                                        minimumSize: const Size(0, 38),
                                      ),
                                      child: const Text('Activate'),
                                    ),
                                    TextButton(
                                      onPressed: () => _openRoleEditor(user),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AdminTheme.primary,
                                        minimumSize: const Size(0, 38),
                                      ),
                                      child: const Text('Edit Roles'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),

              // ── Sequential Flow Footer ─────────────────────────────────
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AdminTheme.border)),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: widget.onBackToDashboard,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 17),
                      label: const Text('Admin Home'),
                    ),
                    FilledButton.icon(
                      onPressed: widget.onNextToCategories,
                      style: FilledButton.styleFrom(
                        backgroundColor: AdminTheme.primary,
                        minimumSize: const Size(0, 42),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                      label: const Text('Next: Manage Categories'),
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

class _UserRolesDialog extends StatefulWidget {
  const _UserRolesDialog({required this.user});

  final SkillHerUser user;

  @override
  State<_UserRolesDialog> createState() => _UserRolesDialogState();
}

class _UserRolesDialogState extends State<_UserRolesDialog> {
  late final Set<SkillHerRole> _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.user.roles.toSet();
  }

  List<SkillHerRole> get _allowedRoles => widget.user.gender == UserGender.male
      ? const <SkillHerRole>[SkillHerRole.customer, SkillHerRole.learner]
      : const <SkillHerRole>[
          SkillHerRole.provider,
          SkillHerRole.teacher,
          SkillHerRole.learner,
          SkillHerRole.customer,
        ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Roles: ${widget.user.fullName}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.user.gender == UserGender.male)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'SRS Rule: Male accounts are restricted to Customer / Learner roles.',
                style: TextStyle(color: AdminTheme.muted, fontSize: 12),
              ),
            ),
          ..._allowedRoles.map((role) {
            final checked = _selected.contains(role);
            return CheckboxListTile(
              value: checked,
              activeColor: AdminTheme.primary,
              contentPadding: EdgeInsets.zero,
              title: Text(
                role.label,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(role.subtitle, style: const TextStyle(fontSize: 12)),
              onChanged: (v) {
                setState(() {
                  if (v == true) {
                    _selected.add(role);
                  } else if (_selected.length > 1) {
                    _selected.remove(role);
                  }
                });
              },
            );
          }),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selected.toList()),
          style: FilledButton.styleFrom(
            backgroundColor: AdminTheme.primary,
            minimumSize: const Size(0, 40),
          ),
          child: const Text('Save Roles'),
        ),
      ],
    );
  }
}

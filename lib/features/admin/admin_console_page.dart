import 'package:flutter/material.dart';

import '../../core/models/skillher_models.dart';
import '../../core/state/skillher_app_state.dart';
import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_logo.dart';
import '../../widgets/skillher_scope.dart';
import '../create/create_listing_page.dart';
import '../home/models/home_models.dart';

/// WF-14 & WF-15 Super Admin Panel Dashboard aligned with SkillHer SRS Page 14
/// (`UC-10`, `Flowchart 1C`). Grants Admin Team full control over users,
/// categories, content, and requests, plus previews of Freelancer & Client portals.
class AdminConsolePage extends StatefulWidget {
  const AdminConsolePage({
    super.key,
    this.onSignOut,
    this.onOpenMarketplace,
    this.onOpenFreelancerHome,
    this.onOpenClientHome,
  });

  final VoidCallback? onSignOut;
  final VoidCallback? onOpenMarketplace;
  final VoidCallback? onOpenFreelancerHome;
  final VoidCallback? onOpenClientHome;

  @override
  State<AdminConsolePage> createState() => _AdminConsolePageState();
}

class _AdminConsolePageState extends State<AdminConsolePage> {
  int _tabIndex = 0; // 0: Overview, 1: Users, 2: Cats., 3: Content

  // Users tab filters
  final TextEditingController _userSearchController = TextEditingController();
  String _userQuery = '';
  String _userFilter = 'All'; // All | Women | Male | Verified | Suspended

  // Content tab switcher
  int _contentSubTab = 0; // 0: Services, 1: Tutorials, 2: Requests

  @override
  void dispose() {
    _userSearchController.dispose();
    super.dispose();
  }

  Future<void> _showAddCategoryDialog() async {
    final msg = await showDialog<String>(
      context: context,
      builder: (_) => const _AddCategoryDialog(),
    );
    if (!mounted || msg == null) return;
    _showSnack(msg);
  }

  Future<void> _showBroadcastDialog() async {
    final result = await showDialog<({String title, String body})>(
      context: context,
      builder: (_) => const _BroadcastDialog(),
    );
    if (!mounted || result == null) return;
    SkillHerScope.of(context).sendAdminBroadcast(
      title: result.title,
      body: result.body,
    );
    _showSnack('Broadcast alert sent to platform notifications.');
  }

  Future<void> _showAddUserDialog() async {
    final result = await showDialog<
        ({
          String name,
          String email,
          String city,
          UserGender gender,
          List<SkillHerRole> roles,
        })>(
      context: context,
      builder: (_) => const _AddUserDialog(),
    );
    if (!mounted || result == null) return;
    final err = SkillHerScope.of(context).createUserByAdmin(
      fullName: result.name,
      email: result.email,
      city: result.city,
      gender: result.gender,
      roles: result.roles,
    );
    _showSnack(err ?? 'Added "${result.name}" to SkillHer platform.');
  }

  Future<void> _showEditRolesDialog(SkillHerUser user) async {
    final selected = Set<SkillHerRole>.from(user.roles);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text('Manage Roles • ${user.firstName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gender: ${user.gender.label} • ${user.email}',
                style: const TextStyle(
                  color: SkillHerTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SkillHerRole.values.map((role) {
                  final disabledForMale = user.gender == UserGender.male &&
                      (role == SkillHerRole.provider ||
                          role == SkillHerRole.teacher);
                  final isOn = selected.contains(role);
                  return FilterChip(
                    selected: isOn,
                    label: Text(role.label),
                    onSelected: disabledForMale
                        ? null
                        : (val) {
                            setDialog(() {
                              if (val) {
                                selected.add(role);
                              } else if (selected.length > 1) {
                                selected.remove(role);
                              }
                            });
                          },
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              child: const Text('Save Roles'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || saved != true) return;
    SkillHerScope.of(context).updateUserRoles(user.userId, selected.toList());
    _showSnack('Updated roles for ${user.fullName}.');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 840;
        final state = SkillHerScope.of(context);

        if (isWide) {
          return Scaffold(
            backgroundColor: const Color(0xFFF4F6FA),
            body: Row(
              children: [
                _buildSidebarRail(state),
                Expanded(
                  child: Column(
                    children: [
                      _buildDesktopTopBar(state),
                      Expanded(child: _buildBody(context)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF4F6FA),
          appBar: AppBar(
            backgroundColor: SkillHerTheme.navy,
            foregroundColor: Colors.white,
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    _tabIndex == 0 ? 'Admin Console' : 'Manage Platform',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: SkillHerTheme.rose,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'SUPER ADMIN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Broadcast Alert',
                onPressed: _showBroadcastDialog,
                icon: const Icon(Icons.campaign_outlined),
              ),
              if (widget.onOpenFreelancerHome != null ||
                  widget.onOpenClientHome != null ||
                  widget.onOpenMarketplace != null)
                PopupMenuButton<String>(
                  tooltip: 'Switch Portal View',
                  icon: const Icon(Icons.swap_horiz_rounded),
                  onSelected: (choice) {
                    if (choice == 'freelancer') {
                      (widget.onOpenFreelancerHome ?? widget.onOpenMarketplace)
                          ?.call();
                    } else if (choice == 'client') {
                      (widget.onOpenClientHome ?? widget.onOpenMarketplace)
                          ?.call();
                    }
                  },
                  itemBuilder: (_) => const <PopupMenuEntry<String>>[
                    PopupMenuItem(
                      value: 'freelancer',
                      child: Text('Freelancer Home'),
                    ),
                    PopupMenuItem(
                      value: 'client',
                      child: Text('Client Home'),
                    ),
                  ],
                ),
              if (widget.onSignOut != null)
                IconButton(
                  tooltip: 'Sign Out',
                  onPressed: widget.onSignOut,
                  icon: const Icon(Icons.logout_rounded),
                ),
            ],
          ),
          body: _buildBody(context),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                label: 'Users',
              ),
              NavigationDestination(
                icon: Icon(Icons.category_outlined),
                label: 'Cats.',
              ),
              NavigationDestination(
                icon: Icon(Icons.fact_check_outlined),
                label: 'Content',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSidebarRail(SkillHerAppState state) {
    const items = <({IconData icon, String label})>[
      (icon: Icons.dashboard_outlined, label: 'Overview'),
      (icon: Icons.people_outline, label: 'Users'),
      (icon: Icons.category_outlined, label: 'Cats.'),
      (icon: Icons.fact_check_outlined, label: 'Content'),
    ];

    return Material(
      color: SkillHerTheme.navy,
      child: Container(
        width: 244,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SkillHerLogo(size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SkillHer',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: SkillHerTheme.rose,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'SUPER ADMIN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...List<Widget>.generate(items.length, (i) {
            final selected = _tabIndex == i;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                onTap: () => setState(() => _tabIndex = i),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                tileColor: selected
                    ? const Color(0x33FFFFFF)
                    : Colors.transparent,
                leading: Icon(
                  items[i].icon,
                  color: selected ? Colors.white : const Color(0xFFCBD5E1),
                ),
                title: Text(
                  items[i].label,
                  style: TextStyle(
                    color: selected ? Colors.white : const Color(0xFFCBD5E1),
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: _showBroadcastDialog,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0x4DFFFFFF)),
              backgroundColor: Colors.transparent,
            ),
            icon: const Icon(Icons.campaign_outlined, size: 18),
            label: const Text('Broadcast Alert'),
          ),
          if (widget.onOpenFreelancerHome != null ||
              widget.onOpenMarketplace != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: widget.onOpenFreelancerHome ?? widget.onOpenMarketplace,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0x4DFFFFFF)),
                backgroundColor: Colors.transparent,
              ),
              icon: const Icon(Icons.work_outline_rounded, size: 18),
              label: const Text('Freelancer Home'),
            ),
          ],
          if (widget.onOpenClientHome != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: widget.onOpenClientHome,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0x4DFFFFFF)),
                backgroundColor: Colors.transparent,
              ),
              icon: const Icon(Icons.shopping_bag_outlined, size: 18),
              label: const Text('Client Home'),
            ),
          ],
          if (widget.onSignOut != null) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: widget.onSignOut,
              style: FilledButton.styleFrom(
                backgroundColor: SkillHerTheme.rose,
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Sign Out'),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            state.currentUser.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildDesktopTopBar(SkillHerAppState state) {
    final totalPending =
        state.pendingServices.length + state.pendingTutorials.length;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: SkillHerTheme.border)),
      ),
      child: Row(
        children: [
          Text(
            _tabIndex == 0 ? 'Admin Console' : 'Manage Platform',
            style: const TextStyle(
              color: SkillHerTheme.navy,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFCE7F3),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '$totalPending Pending Moderation',
              style: const TextStyle(
                color: Color(0xFFDB2777),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 17,
            backgroundColor: const Color(0xFFF3E8FF),
            child: Text(
              state.currentUser.initials,
              style: const TextStyle(
                color: Color(0xFF5B2D90),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return switch (_tabIndex) {
      0 => _buildOverview(context),
      1 => _buildUsersTab(context),
      2 => _buildCategoriesTab(context),
      _ => _buildContentTab(context),
    };
  }

  Widget _buildOverview(BuildContext context) {
    final state = SkillHerScope.of(context);
    final pendingServices = state.pendingServices;
    final pendingTutorials = state.pendingTutorials;
    final totalPending = pendingServices.length + pendingTutorials.length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Super Admin Governance Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[SkillHerTheme.navy, Color(0xFF5B2D90)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x1F142F4C),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SUPER ADMIN COMMAND CENTER',
                    style: TextStyle(
                      color: Color(0xFFFCE7F3),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'SkillHer Platform Governance & Analytics',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      const _BannerBadge(
                        icon: Icons.block,
                        label: 'Cooking Rule: Blocked',
                      ),
                      _BannerBadge(
                        icon: Icons.verified_user_outlined,
                        label: '${state.verifiedUsersCount} Verified Users',
                      ),
                      _BannerBadge(
                        icon: Icons.check_circle_outline,
                        label: '${state.completedRequestsCount} Completed Orders',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4 KPI Cards
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 100,
              ),
              itemBuilder: (_, index) => switch (index) {
                0 => _KpiCard(
                    icon: Icons.people_outline,
                    value: '${state.allUsers.length}',
                    label: 'Total Users',
                    sublabel: '${state.verifiedUsersCount} verified',
                    color: SkillHerTheme.navy,
                  ),
                1 => _KpiCard(
                    icon: Icons.storefront_outlined,
                    value: '${state.activeServices.length}',
                    label: 'Active Services',
                    sublabel: '${pendingServices.length} pending',
                    color: SkillHerTheme.rose,
                  ),
                2 => _KpiCard(
                    icon: Icons.play_circle_outline,
                    value: '${state.activeTutorials.length}',
                    label: 'Tutorials',
                    sublabel: '${pendingTutorials.length} pending',
                    color: SkillHerTheme.teal,
                  ),
                _ => _KpiCard(
                    icon: Icons.assignment_outlined,
                    value: '${state.openRequestsCount}',
                    label: 'Open Requests',
                    sublabel: '${state.completedRequestsCount} completed',
                    color: const Color(0xFF7C3AED),
                  ),
              },
            ),
            const SizedBox(height: 20),

            // Moderation Queue (WF-14)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Moderation Queue ($totalPending Pending)',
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
                  onPressed: () => setState(() => _tabIndex = 3),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (totalPending == 0)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('All listings moderated. Queue is clear!'),
                ),
              ),
            ...pendingServices.map(
              (svc) => _ModerationCard(
                badge: 'SERVICE',
                title: svc.title,
                subtitle:
                    'By ${svc.providerName} • ${svc.categoryLabel} • PKR ${svc.priceMinPkr}',
                onApprove: () {
                  state.moderateService(svc.serviceId, true);
                  _showSnack('Approved service "${svc.title}".');
                },
                onReject: () {
                  state.moderateService(svc.serviceId, false);
                  _showSnack('Rejected service "${svc.title}".');
                },
              ),
            ),
            ...pendingTutorials.map(
              (tut) => _ModerationCard(
                badge: 'TUTORIAL',
                title: tut.title,
                subtitle:
                    'By ${tut.teacherName} • ${tut.categoryLabel} • ${tut.resourceType}',
                onApprove: () {
                  state.moderateTutorial(tut.tutorialId, true);
                  _showSnack('Approved tutorial "${tut.title}".');
                },
                onReject: () {
                  state.moderateTutorial(tut.tutorialId, false);
                  _showSnack('Rejected tutorial "${tut.title}".');
                },
              ),
            ),
            const SizedBox(height: 20),

            // Category Analytics Breakdown (7 Allowed + Cooking Blocked)
            _buildCategoryAnalyticsCard(state),
            const SizedBox(height: 16),

            // Audit / Recent Alerts Card
            _buildRecentActivityCard(state),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryAnalyticsCard(SkillHerAppState state) {
    final maxItems = 4.0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SkillHerTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '7 Allowed Categories Distribution',
            style: TextStyle(
              color: SkillHerTheme.navy,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...state.categories.map((cat) {
            final svcCount = state.allServices
                .where((s) => s.categoryId == cat.id)
                .length;
            final tutCount = state.allTutorials
                .where((t) => t.categoryId == cat.id)
                .length;
            final total = svcCount + tutCount;
            final ratio = (total / maxItems).clamp(0.12, 1.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        cat.fullName,
                        style: const TextStyle(
                          color: SkillHerTheme.navy,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$svcCount services • $tutCount tutorials',
                        style: const TextStyle(
                          color: SkillHerTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFF3E8FF),
                      color: cat.sortOrder.isEven
                          ? SkillHerTheme.rose
                          : SkillHerTheme.teal,
                    ),
                  ),
                ],
              ),
            );
          }),
          const Divider(),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Excluded: Cooking / Baking / Recipe',
                style: TextStyle(
                  color: SkillHerTheme.rose,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '0 (Hard Blocked)',
                style: TextStyle(
                  color: SkillHerTheme.rose,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityCard(SkillHerAppState state) {
    final recent = state.notifications.take(4).toList();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SkillHerTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Platform Activity',
            style: TextStyle(
              color: SkillHerTheme.navy,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ...recent.map(
            (n) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFFCE7F3),
                child: Icon(
                  n.type == 'admin'
                      ? Icons.admin_panel_settings_outlined
                      : Icons.notifications_none,
                  size: 16,
                  color: SkillHerTheme.rose,
                ),
              ),
              title: Text(
                n.title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text('${n.body} • ${n.timeLabel}'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab(BuildContext context) {
    final state = SkillHerScope.of(context);
    final users = state.allUsers.where((u) {
      if (_userFilter == 'Team Admin' && !u.isAdmin) return false;
      if (_userFilter == 'Women' && u.gender != UserGender.female) return false;
      if (_userFilter == 'Male' && u.gender != UserGender.male) return false;
      if (_userFilter == 'Verified' && !u.isVerified) return false;
      if (_userFilter == 'Suspended' && u.isActive) return false;
      if (_userQuery.isNotEmpty) {
        final q = _userQuery.toLowerCase();
        return u.fullName.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q) ||
            u.city.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    const filters = <String>[
      'All',
      'Team Admin',
      'Women',
      'Male',
      'Verified',
      'Suspended',
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Users (${state.allUsers.length})',
                    style: const TextStyle(
                      color: SkillHerTheme.navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _showAddUserDialog,
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: const Text('+ Add Team / User'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _userSearchController,
              onChanged: (v) => setState(() => _userQuery = v.trim()),
              decoration: const InputDecoration(
                hintText: 'Search users by name, email, or city...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: filters.map((f) {
                return ChoiceChip(
                  label: Text(f),
                  selected: _userFilter == f,
                  selectedColor: SkillHerTheme.navy,
                  labelStyle: TextStyle(
                    color: _userFilter == f ? Colors.white : SkillHerTheme.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _userFilter = f),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            ...users.map(
              (user) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFF3E8FF),
                            child: Text(
                              user.initials,
                              style: const TextStyle(
                                color: Color(0xFF5B2D90),
                                fontWeight: FontWeight.w700,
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
                                    Flexible(
                                      child: Text(
                                        user.fullName,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: SkillHerTheme.navy,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (user.isVerified) ...[
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.verified_rounded,
                                        size: 16,
                                        color: SkillHerTheme.teal,
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  '${user.email} • ${user.gender.label} • ${user.city}',
                                  style: const TextStyle(
                                    color: SkillHerTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          ...user.roles.map(
                            (r) => Chip(
                              label: Text(
                                r.label,
                                style: const TextStyle(fontSize: 11),
                              ),
                              backgroundColor: const Color(0xFFFCE7F3),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ActionChip(
                            label: Text(
                              user.isVerified ? 'Verified ✓' : 'Verify User',
                              style: const TextStyle(fontSize: 11),
                            ),
                            onPressed: () =>
                                state.toggleUserVerified(user.userId),
                          ),
                          ActionChip(
                            label: Text(
                              user.isActive ? 'Active' : 'Suspended',
                              style: TextStyle(
                                fontSize: 11,
                                color: user.isActive ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: user.userId == state.currentUser.userId
                                ? null
                                : () => state.toggleUserActive(user.userId),
                          ),
                          ActionChip(
                            label: const Text(
                              'Edit Roles',
                              style: TextStyle(fontSize: 11),
                            ),
                            onPressed: () => _showEditRolesDialog(user),
                          ),
                          if (user.userId != state.currentUser.userId)
                            ActionChip(
                              label: const Text(
                                'Remove',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: SkillHerTheme.rose,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: () {
                                state.deleteUser(user.userId);
                                _showSnack('Removed ${user.fullName}.');
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesTab(BuildContext context) {
    final state = SkillHerScope.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Categories (${state.categories.length})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SkillHerTheme.navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _showAddCategoryDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Cat.'),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4E6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SkillHerTheme.rose),
              ),
              child: const Row(
                children: [
                  Icon(Icons.block, color: SkillHerTheme.rose, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Rule Active: "Cooking" category blocked across forms, seeds & Firestore Rules.',
                      style: TextStyle(
                        color: SkillHerTheme.rose,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ...state.categories.map((cat) {
              final enabled = state.isCategoryEnabled(cat.id);
              final svcCount = state.allServices
                  .where((s) => s.categoryId == cat.id)
                  .length;
              final tutCount = state.allTutorials
                  .where((t) => t.categoryId == cat.id)
                  .length;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: SwitchListTile(
                  value: enabled,
                  secondary: CircleAvatar(
                    backgroundColor: const Color(0xFFF3E8FF),
                    child: Icon(cat.icon, color: SkillHerTheme.navy, size: 18),
                  ),
                  title: Text(
                    '${cat.sortOrder}. ${cat.fullName}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'slug: ${cat.id} • $svcCount services • $tutCount tutorials',
                  ),
                  onChanged: (_) => state.toggleCategoryEnabled(cat.id),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildContentTab(BuildContext context) {
    final state = SkillHerScope.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Platform Content & Requests Oversight',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: SkillHerTheme.navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CreateListingPage(
                        initialIsService: _contentSubTab != 1,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('+ Add Listing'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text('Services (${state.allServices.length})'),
                  selected: _contentSubTab == 0,
                  selectedColor: SkillHerTheme.navy,
                  labelStyle: TextStyle(
                    color: _contentSubTab == 0
                        ? Colors.white
                        : SkillHerTheme.navy,
                  ),
                  onSelected: (_) => setState(() => _contentSubTab = 0),
                ),
                ChoiceChip(
                  label: Text('Tutorials (${state.allTutorials.length})'),
                  selected: _contentSubTab == 1,
                  selectedColor: SkillHerTheme.navy,
                  labelStyle: TextStyle(
                    color: _contentSubTab == 1
                        ? Colors.white
                        : SkillHerTheme.navy,
                  ),
                  onSelected: (_) => setState(() => _contentSubTab = 1),
                ),
                ChoiceChip(
                  label: Text('Requests (${state.allRequests.length})'),
                  selected: _contentSubTab == 2,
                  selectedColor: SkillHerTheme.navy,
                  labelStyle: TextStyle(
                    color: _contentSubTab == 2
                        ? Colors.white
                        : SkillHerTheme.navy,
                  ),
                  onSelected: (_) => setState(() => _contentSubTab = 2),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_contentSubTab == 0)
              ...state.allServices.map(
                (s) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      s.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${s.providerName} • ${s.categoryLabel} • ${s.status.label}${s.isActive ? "" : " (Paused)"}',
                    ),
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        if (s.status != ListingStatus.active) ...[
                          IconButton(
                            tooltip: 'Approve',
                            icon: const Icon(
                              Icons.check_circle_outline,
                              color: Colors.green,
                            ),
                            onPressed: () {
                              state.moderateService(s.serviceId, true);
                              _showSnack('Approved service "${s.title}".');
                            },
                          ),
                          if (s.status == ListingStatus.pendingReview)
                            IconButton(
                              tooltip: 'Reject',
                              icon: const Icon(
                                Icons.cancel_outlined,
                                color: SkillHerTheme.rose,
                              ),
                              onPressed: () {
                                state.moderateService(s.serviceId, false);
                                _showSnack('Rejected service "${s.title}".');
                              },
                            ),
                        ],
                        IconButton(
                          tooltip: s.isActive ? 'Pause' : 'Resume',
                          icon: Icon(
                            s.isActive
                                ? Icons.pause_circle_outline
                                : Icons.play_circle_outline,
                            color: SkillHerTheme.teal,
                          ),
                          onPressed: () {
                            state.toggleServicePause(s.serviceId);
                            _showSnack(
                              s.isActive
                                  ? 'Paused "${s.title}".'
                                  : 'Resumed "${s.title}".',
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Delete Service',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: SkillHerTheme.rose,
                          ),
                          onPressed: () {
                            state.deleteService(s.serviceId);
                            _showSnack('Deleted service "${s.title}".');
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (_contentSubTab == 1)
              ...state.allTutorials.map(
                (t) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      t.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${t.teacherName} • ${t.resourceType} • ${t.status.label}',
                    ),
                    trailing: Wrap(
                      spacing: 2,
                      children: [
                        if (t.status != ListingStatus.active) ...[
                          IconButton(
                            tooltip: 'Approve',
                            icon: const Icon(
                              Icons.check_circle_outline,
                              color: Colors.green,
                            ),
                            onPressed: () {
                              state.moderateTutorial(t.tutorialId, true);
                              _showSnack('Approved tutorial "${t.title}".');
                            },
                          ),
                          if (t.status == ListingStatus.pendingReview)
                            IconButton(
                              tooltip: 'Reject',
                              icon: const Icon(
                                Icons.cancel_outlined,
                                color: SkillHerTheme.rose,
                              ),
                              onPressed: () {
                                state.moderateTutorial(t.tutorialId, false);
                                _showSnack('Rejected tutorial "${t.title}".');
                              },
                            ),
                        ],
                        IconButton(
                          tooltip: 'Delete Tutorial',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: SkillHerTheme.rose,
                          ),
                          onPressed: () {
                            state.deleteTutorial(t.tutorialId);
                            _showSnack('Deleted tutorial "${t.title}".');
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...state.allRequests.map(
                (r) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.serviceTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: SkillHerTheme.navy,
                                ),
                              ),
                            ),
                            Chip(
                              label: Text(
                                r.status.label,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${r.customerName} → ${r.providerName} • ${r.preferredDate}'
                          '${r.rating != null ? ' • ${r.rating}★' : ''}'
                          '${r.paymentNote != null ? ' • ${r.paymentNote}' : ''}',
                          style: const TextStyle(
                            color: SkillHerTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        if (r.status == RequestStatus.pending ||
                            r.status == RequestStatus.accepted ||
                            r.status == RequestStatus.inProgress) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            children: [
                              if (r.status == RequestStatus.pending)
                                ActionChip(
                                  label: const Text(
                                    'Accept',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  onPressed: () {
                                    state.overrideRequestStatusByAdmin(
                                      r.requestId,
                                      RequestStatus.accepted,
                                    );
                                    _showSnack('Request accepted by Admin.');
                                  },
                                ),
                              if (r.status != RequestStatus.pending)
                                ActionChip(
                                  label: const Text(
                                    'Complete',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  onPressed: () {
                                    state.overrideRequestStatusByAdmin(
                                      r.requestId,
                                      RequestStatus.completed,
                                    );
                                    _showSnack('Request marked DONE.');
                                  },
                                ),
                              ActionChip(
                                label: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: SkillHerTheme.rose,
                                  ),
                                ),
                                onPressed: () {
                                  state.overrideRequestStatusByAdmin(
                                    r.requestId,
                                    RequestStatus.cancelled,
                                  );
                                  _showSnack('Request cancelled by Admin.');
                                },
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BannerBadge extends StatelessWidget {
  const _BannerBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.sublabel,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final String sublabel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SkillHerTheme.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F142F4C),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFF3E8FF),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SkillHerTheme.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  sublabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SkillHerTheme.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModerationCard extends StatelessWidget {
  const _ModerationCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.onApprove,
    required this.onReject,
  });

  final String badge;
  final String title;
  final String subtitle;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCE7F3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Color(0xFFDB2777),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SkillHerTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: SkillHerTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onReject,
                    style: FilledButton.styleFrom(
                      backgroundColor: SkillHerTheme.rose,
                      minimumSize: const Size(0, 38),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: onApprove,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      minimumSize: const Size(0, 38),
                    ),
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog();

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Category (Rule Guard)'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: 'Try typing "Cooking" to test rule block',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final result =
                SkillHerScope.of(context).tryAddCategory(_controller.text);
            Navigator.of(context).pop(result);
          },
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          child: const Text('Check Rule'),
        ),
      ],
    );
  }
}

class _BroadcastDialog extends StatefulWidget {
  const _BroadcastDialog();

  @override
  State<_BroadcastDialog> createState() => _BroadcastDialogState();
}

class _BroadcastDialogState extends State<_BroadcastDialog> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _bodyCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Super Admin Broadcast (FCM)'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Announcement Title',
              hintText: 'e.g., New Graphic Design Workshop',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bodyCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Message Body',
              hintText: 'Visible in Notifications Center...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_titleCtrl.text.trim().isEmpty ||
                _bodyCtrl.text.trim().isEmpty) {
              return;
            }
            Navigator.of(context).pop((
              title: _titleCtrl.text.trim(),
              body: _bodyCtrl.text.trim(),
            ));
          },
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          child: const Text('Send Alert'),
        ),
      ],
    );
  }
}

class _AddUserDialog extends StatefulWidget {
  const _AddUserDialog();

  @override
  State<_AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<_AddUserDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _cityCtrl = TextEditingController(text: 'Bannu');
  UserGender _gender = UserGender.female;
  String _preset = 'Team Admin';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  List<SkillHerRole> _rolesForPreset() {
    switch (_preset) {
      case 'Team Admin':
        return const <SkillHerRole>[SkillHerRole.admin];
      case 'Freelancer':
        return _gender == UserGender.female
            ? const <SkillHerRole>[SkillHerRole.provider, SkillHerRole.learner]
            : const <SkillHerRole>[SkillHerRole.customer];
      case 'Teacher':
        return _gender == UserGender.female
            ? const <SkillHerRole>[SkillHerRole.teacher, SkillHerRole.learner]
            : const <SkillHerRole>[SkillHerRole.learner];
      default:
        return const <SkillHerRole>[SkillHerRole.customer];
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Team Admin / Member'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                hintText: 'wajiha.admin@skillher.pk',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _cityCtrl,
              decoration: const InputDecoration(labelText: 'City'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Gender',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: UserGender.values.map((g) {
                return ChoiceChip(
                  label: Text(g.label),
                  selected: _gender == g,
                  onSelected: (_) => setState(() {
                    _gender = g;
                    if (g == UserGender.male &&
                        (_preset == 'Freelancer' || _preset == 'Teacher')) {
                      _preset = 'Client';
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            const Text(
              'Account Portal Type',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <String>['Team Admin', 'Freelancer', 'Teacher', 'Client']
                  .map((p) {
                final disabledForMale = _gender == UserGender.male &&
                    (p == 'Freelancer' || p == 'Teacher');
                return ChoiceChip(
                  label: Text(p),
                  selected: _preset == p,
                  onSelected: disabledForMale
                      ? null
                      : (_) => setState(() => _preset = p),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop((
              name: _nameCtrl.text,
              email: _emailCtrl.text,
              city: _cityCtrl.text,
              gender: _gender,
              roles: _rolesForPreset(),
            ));
          },
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          child: const Text('Create User'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/state/skillher_app_state.dart';
import '../../../widgets/skillher_scope.dart';
import '../../auth/login_page.dart';
import '../services/admin_controller.dart';
import '../widgets/admin_theme.dart';
import 'admin_categories_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_moderate_screen.dart';
import 'admin_users_screen.dart';

/// Root Administrator Module shell enforcing strict Admin-only access and the
/// exact 4-step flowchart:
/// `Admin Dashboard -> Manage Users & Roles -> Manage Categories -> Moderate Content -> Back to Admin Home`.
class AdminPortalShell extends StatefulWidget {
  const AdminPortalShell({
    super.key,
    this.controller,
    this.onLogout,
  });

  final AdminController? controller;
  final VoidCallback? onLogout;

  @override
  State<AdminPortalShell> createState() => _AdminPortalShellState();
}

class _AdminPortalShellState extends State<AdminPortalShell> {
  SkillHerAppState? _fallbackAppState;
  AdminController? _ownedController;
  final ScrollController _dashboardScrollCtrl = ScrollController();
  int _selectedIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.controller == null && _ownedController == null) {
      final scopeState = SkillHerScope.maybeOf(context);
      final targetState = scopeState ??
          (_fallbackAppState = SkillHerAppState(preloadSampleData: false));
      _ownedController = AdminController(appState: targetState);
    }
  }

  AdminController _resolveController() =>
      widget.controller ?? _ownedController!;

  @override
  void dispose() {
    _dashboardScrollCtrl.dispose();
    _ownedController?.dispose();
    _fallbackAppState?.dispose();
    super.dispose();
  }

  void _goToStep(int index, {bool resetDashboardScroll = false}) {
    setState(() => _selectedIndex = index.clamp(0, 3));
    if (resetDashboardScroll && _dashboardScrollCtrl.hasClients) {
      _dashboardScrollCtrl.jumpTo(0);
    }
  }

  void _handleLogout(BuildContext context, AdminController ctrl) {
    ctrl.signOutAdmin();
    if (widget.onLogout != null) {
      widget.onLogout!();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _resolveController();

    final baseTheme = Theme.of(context);
    final adminTheme = baseTheme.copyWith(
      scaffoldBackgroundColor: AdminTheme.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AdminTheme.primary,
        primary: AdminTheme.primary,
        surface: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AdminTheme.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 42),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AdminTheme.primary,
          minimumSize: const Size(0, 42),
        ),
      ),
    );

    return Theme(
      data: adminTheme,
      child: AnimatedBuilder(
        animation: ctrl,
        builder: (context, _) {
          if (!ctrl.isAdminAuthorized) {
            return AdminAccessBlockedView(
              onBackToLogin: () => _handleLogout(context, ctrl),
            );
          }

          final titles = <String>[
            'Admin Dashboard',
            'Manage Users & Roles',
            'Manage Categories',
            'Moderate Content',
          ];

          final screens = <Widget>[
            AdminDashboardScreen(
              controller: ctrl,
              scrollController: _dashboardScrollCtrl,
              onOpenUsers: () => _goToStep(1),
              onOpenCategories: () => _goToStep(2),
              onOpenModerate: () => _goToStep(3),
              onBackToLogin: () => _handleLogout(context, ctrl),
            ),
            AdminUsersScreen(
              controller: ctrl,
              onBackToDashboard: () =>
                  _goToStep(0, resetDashboardScroll: true),
              onNextToCategories: () => _goToStep(2),
              onBackToLogin: () => _handleLogout(context, ctrl),
            ),
            AdminCategoriesScreen(
              controller: ctrl,
              onBackToUsers: () => _goToStep(1),
              onNextToModerate: () => _goToStep(3),
              onBackToLogin: () => _handleLogout(context, ctrl),
            ),
            AdminModerateScreen(
              controller: ctrl,
              onBackToCategories: () => _goToStep(2),
              onBackToAdminHome: () =>
                  _goToStep(0, resetDashboardScroll: true),
              onBackToLogin: () => _handleLogout(context, ctrl),
            ),
          ];

          return Scaffold(
            backgroundColor: AdminTheme.bg,
            appBar: AppBar(
              backgroundColor: Colors.white,
              foregroundColor: AdminTheme.ink,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
              title: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AdminTheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titles[_selectedIndex],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AdminTheme.ink,
                          ),
                        ),
                        Text(
                          ctrl.currentUser.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AdminTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: OutlinedButton.icon(
                    onPressed: () => _handleLogout(context, ctrl),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminTheme.crimson,
                      side: const BorderSide(color: AdminTheme.crimson),
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 16),
                    label: const Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                // ── Flowchart Stepper Header ───────────────────────────────
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FlowStepPill(
                          step: '1',
                          label: 'Dashboard',
                          active: _selectedIndex == 0,
                          onTap: () => _goToStep(0),
                        ),
                        const _FlowArrow(),
                        _FlowStepPill(
                          step: '2',
                          label: 'Users & Roles',
                          active: _selectedIndex == 1,
                          onTap: () => _goToStep(1),
                        ),
                        const _FlowArrow(),
                        _FlowStepPill(
                          step: '3',
                          label: 'Categories',
                          active: _selectedIndex == 2,
                          onTap: () => _goToStep(2),
                        ),
                        const _FlowArrow(),
                        _FlowStepPill(
                          step: '4',
                          label: 'Moderate Content',
                          active: _selectedIndex == 3,
                          onTap: () => _goToStep(3),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, color: AdminTheme.border),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: screens,
                  ),
                ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              backgroundColor: Colors.white,
              indicatorColor: AdminTheme.primaryTint,
              selectedIndex: _selectedIndex,
              onDestinationSelected: _goToStep,
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(
                    Icons.dashboard_rounded,
                    color: AdminTheme.primary,
                  ),
                  label: 'Admin Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(
                    Icons.people_rounded,
                    color: AdminTheme.primary,
                  ),
                  label: 'Users',
                ),
                NavigationDestination(
                  icon: Icon(Icons.category_outlined),
                  selectedIcon: Icon(
                    Icons.category_rounded,
                    color: AdminTheme.primary,
                  ),
                  label: 'Categories',
                ),
                NavigationDestination(
                  icon: Icon(Icons.fact_check_outlined),
                  selectedIcon: Icon(
                    Icons.fact_check_rounded,
                    color: AdminTheme.primary,
                  ),
                  label: 'Moderate',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FlowStepPill extends StatelessWidget {
  const _FlowStepPill({
    required this.step,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String step;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AdminTheme.primary : AdminTheme.primaryTint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$step. $label',
              style: TextStyle(
                color: active ? Colors.white : AdminTheme.primaryDark,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlowArrow extends StatelessWidget {
  const _FlowArrow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Icon(
        Icons.chevron_right_rounded,
        size: 16,
        color: AdminTheme.muted,
      ),
    );
  }
}

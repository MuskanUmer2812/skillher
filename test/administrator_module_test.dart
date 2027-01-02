import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillher/core/models/skillher_models.dart';
import 'package:skillher/core/state/skillher_app_state.dart';
import 'package:skillher/features/administrator/models/admin_models.dart';
import 'package:skillher/features/administrator/screens/admin_categories_screen.dart';
import 'package:skillher/features/administrator/screens/admin_dashboard_screen.dart';
import 'package:skillher/features/administrator/screens/admin_moderate_screen.dart';
import 'package:skillher/features/administrator/screens/admin_portal_shell.dart';
import 'package:skillher/features/administrator/screens/admin_users_screen.dart';
import 'package:skillher/features/administrator/services/admin_controller.dart';
import 'package:skillher/features/administrator/widgets/admin_theme.dart';
import 'package:skillher/features/auth/login_page.dart';
import 'package:skillher/main_admin.dart';
import 'package:skillher/widgets/skillher_scope.dart';

void main() {
  testWidgets(
      'Only Admin accounts can open Administrator screens; non-admin users are blocked',
      (tester) async {
    final appState = SkillHerAppState();
    appState.signInWithEmail('ayesha@skillher.pk'); // Woman Provider, NOT admin.
    final controller = AdminController(appState: appState);

    await tester.pumpWidget(
      SkillHerScope(
        state: appState,
        child: MaterialApp(
          home: AdminPortalShell(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AdminAccessBlockedView), findsOneWidget);
    expect(find.text('Administrator Access Only'), findsOneWidget);

    // Direct screen guards also block non-admin access.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdminUsersScreen(
            controller: controller,
            onBackToDashboard: () {},
            onNextToCategories: () {},
          ),
        ),
      ),
    );
    expect(find.text('Administrator Access Only'), findsOneWidget);

    controller.dispose();
    appState.dispose();
  });

  testWidgets(
      'Screen 1: Admin Dashboard shows KPI cards, queues, and queue taps open related screens',
      (tester) async {
    final appState = SkillHerAppState();
    appState.signInWithEmail('usman@skillher.pk');
    appState.submitServiceRequest(
      service: appState.activeServices.first,
      preferredDate: '20 Jan 2027',
      requestNote: 'Admin KPI open request test',
    );
    appState.signInWithEmail('admin@skillher.pk');
    final controller = AdminController(appState: appState);

    await tester.pumpWidget(
      SkillHerScope(
        state: appState,
        child: MaterialApp(
          home: AdminPortalShell(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsWidgets);
    expect(find.text('Platform KPIs & Queues'), findsOneWidget);

    // KPI cards: Total Freelancers, Total Customers, Working Women, Total Users, etc.
    expect(find.text('Total Freelancers'), findsOneWidget);
    expect(find.text('Women Providers'), findsOneWidget);
    expect(find.text('Total Customers'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Working Women'), findsOneWidget);
    expect(find.text('Total Users'), findsOneWidget);
    expect(find.text('Total Services'), findsOneWidget);
    expect(find.text('Pending Requests'), findsOneWidget);
    expect(find.text('Completed Orders'), findsOneWidget);

    final listScroll = find
        .descendant(
          of: find.byType(AdminDashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first;

    // Working Women directory & Customers Taking Services details.
    await tester.scrollUntilVisible(
      find.text('Ayesha Younas'),
      180,
      scrollable: listScroll,
    );
    expect(find.text('Working Women (5)'), findsOneWidget);
    expect(find.text('Ayesha Younas'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('Working Woman: Ayesha Younas'),
      180,
      scrollable: listScroll,
    );
    expect(find.text('Customers Taking Services (1)'), findsOneWidget);
    expect(find.text('Usman Ali'), findsOneWidget);
    expect(find.text('Service: Custom Stitching'), findsOneWidget);
    expect(find.textContaining('Working Woman: Ayesha Younas'), findsOneWidget);

    // Scroll to Queues and test tapping Pending Verifications -> Users screen.
    await tester.scrollUntilVisible(
      find.text('Open Requests'),
      180,
      scrollable: listScroll,
    );
    expect(find.text('Pending Verifications'), findsOneWidget);
    expect(find.text('Pending Listings'), findsOneWidget);
    expect(find.text('Open Requests'), findsOneWidget);

    await tester.ensureVisible(find.text('Pending Verifications'));
    await tester.tap(find.text('Pending Verifications'));
    await tester.pumpAndSettle();
    expect(find.text('Manage Users & Roles'), findsWidgets);

    // Back to Dashboard, tap Pending Listings -> Moderate Content screen.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Admin Home'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Pending Listings'),
      180,
      scrollable: listScroll,
    );
    await tester.ensureVisible(find.text('Pending Listings'));
    await tester.tap(find.text('Pending Listings'));
    await tester.pumpAndSettle();
    expect(find.text('Moderate Content'), findsWidgets);

    controller.dispose();
    appState.dispose();
  });

  testWidgets(
      'Screen 2: Manage Users & Roles supports search, role filter, Verify, Suspend, Activate with immediate UI updates',
      (tester) async {
    final appState = SkillHerAppState();
    appState.signInWithEmail('admin@skillher.pk');
    final controller = AdminController(appState: appState);

    await tester.pumpWidget(
      SkillHerScope(
        state: appState,
        child: MaterialApp(
          home: AdminPortalShell(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Follow step 1 -> step 2: Manage Users & Roles.
    final dashScroll = find
        .descendant(
          of: find.byType(AdminDashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final nextBtn = find.text('Next: Manage Users & Roles');
    await tester.scrollUntilVisible(
      nextBtn,
      200,
      scrollable: dashScroll,
    );
    await tester.drag(dashScroll, const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    expect(find.text('Ayesha Younas'), findsOneWidget);

    // Filter by Customer role -> shows Usman Ali (Pending Verification, Active).
    await tester.tap(
      find.descendant(
        of: find.byType(AdminUsersScreen),
        matching: find.text('Customer'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Usman Ali'), findsOneWidget);
    expect(find.text('Ayesha Younas'), findsNothing);
    expect(find.text('Pending Verification'), findsOneWidget);

    // Verify Usman Ali -> immediate status update.
    final usersScroll = find
        .descendant(
          of: find.byType(AdminUsersScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final verifyBtn = find.widgetWithText(FilledButton, 'Verify').first;
    await tester.scrollUntilVisible(verifyBtn, 120, scrollable: usersScroll);
    await tester.drag(usersScroll, const Offset(0, -100));
    await tester.pumpAndSettle();
    await tester.tap(verifyBtn);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Pending Verification'), findsNothing);
    expect(
      appState.allUsers.firstWhere((u) => u.email == 'usman@skillher.pk').isVerified,
      isTrue,
    );

    // Suspend Usman Ali -> immediate Suspended status pill.
    final suspendBtn = find.widgetWithText(OutlinedButton, 'Suspend').first;
    await tester.ensureVisible(suspendBtn);
    await tester.tap(suspendBtn);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Suspended'), findsWidgets);
    expect(
      appState.allUsers.firstWhere((u) => u.email == 'usman@skillher.pk').isActive,
      isFalse,
    );

    // Activate Usman Ali -> back to Active.
    final activateBtn = find.widgetWithText(OutlinedButton, 'Activate').first;
    await tester.ensureVisible(activateBtn);
    await tester.tap(activateBtn);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(
      appState.allUsers.firstWhere((u) => u.email == 'usman@skillher.pk').isActive,
      isTrue,
    );

    // Search filter works across all roles.
    await tester.tap(
      find.descendant(
        of: find.byType(AdminUsersScreen),
        matching: find.text('All'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AdminUsersScreen),
        matching: find.byType(TextField),
      ),
      'Ayesha',
    );
    await tester.pumpAndSettle();
    expect(find.text('Ayesha Younas'), findsOneWidget);
    expect(find.text('Usman Ali'), findsNothing);

    controller.dispose();
    appState.dispose();
  });

  testWidgets(
      'Screen 3: Manage Categories lists exact 7 approved skills, toggles Enable/Disable, and blocks Cooking/Baking',
      (tester) async {
    final appState = SkillHerAppState();
    appState.signInWithEmail('admin@skillher.pk');
    final controller = AdminController(appState: appState);

    await tester.pumpWidget(
      SkillHerScope(
        state: appState,
        child: MaterialApp(
          home: Scaffold(
            body: AdminCategoriesScreen(
              controller: controller,
              onBackToUsers: () {},
              onNextToModerate: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.categories, hasLength(7));
    for (final catName in AdminCategoryRules.approvedNames) {
      await tester.scrollUntilVisible(
        find.text(catName),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(catName), findsOneWidget);
    }

    // Attempt to add Cooking -> must show blocked message and not be added.
    final catScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Add'),
      -200,
      scrollable: catScroll,
    );
    await tester.drag(catScroll, const Offset(0, 200));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Cooking');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Blocked: "Cooking" is excluded'),
      findsWidgets,
    );

    // Attempt to add Baking -> also blocked.
    await tester.enterText(find.byType(TextField), 'Baking');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Blocked: "Baking" is excluded'),
      findsWidgets,
    );

    // Toggle first category (Stitching) disabled -> reflects Disabled immediately.
    final stitchingSwitch = find.widgetWithText(SwitchListTile, 'Stitching');
    await tester.ensureVisible(stitchingSwitch);
    await tester.tap(stitchingSwitch);
    await tester.pumpAndSettle();
    expect(controller.categories.first.isEnabled, isFalse);
    expect(find.text('Disabled'), findsOneWidget);

    controller.dispose();
    appState.dispose();
  });

  testWidgets(
      'Screen 4: Moderate Content Approve makes listing visible to customers, Reject hides listing, and sequential flow + Logout work',
      (tester) async {
    final appState = SkillHerAppState();
    appState.signInWithEmail('ayesha@skillher.pk');
    appState.submitNewService(
      categoryId: 'stitching',
      title: 'Festive Silk Tailoring',
      description: 'Hand-finished silk tailoring.',
      priceMinPkr: 3000,
      deliveryMode: 'Home / Local',
    );
    appState.signInWithEmail('admin@skillher.pk');
    final controller = AdminController(appState: appState);

    await tester.pumpWidget(
      SkillHerScope(
        state: appState,
        child: MaterialApp(
          home: AdminPortalShell(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Sequential navigation flow:
    // 1. Admin Dashboard -> Next: Manage Users & Roles
    final scrollDash = find
        .descendant(
          of: find.byType(AdminDashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Next: Manage Users & Roles'),
      200,
      scrollable: scrollDash,
    );
    await tester.drag(scrollDash, const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next: Manage Users & Roles'));
    await tester.pumpAndSettle();

    // 2. Manage Users & Roles -> Next: Manage Categories
    await tester.tap(find.text('Next: Manage Categories'));
    await tester.pumpAndSettle();
    expect(find.text('Manage Categories'), findsWidgets);

    // 3. Manage Categories -> Next: Moderate Content
    await tester.tap(find.text('Next: Moderate Content'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminModerateScreen), findsOneWidget);

    // 2 pending listings exist: svc_1099 (SEO Blog Writing Service) + Festive Silk Tailoring.
    expect(controller.pendingListings.length, 2);
    final modScroll = find
        .descendant(
          of: find.byType(AdminModerateScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('SEO Blog Writing Service'),
      140,
      scrollable: modScroll,
    );
    expect(find.text('SEO Blog Writing Service'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Festive Silk Tailoring'),
      140,
      scrollable: modScroll,
    );
    expect(find.text('Festive Silk Tailoring'), findsOneWidget);

    // Ensure first pending card ('SEO Blog Writing Service') is visible and Approve it.
    await tester.scrollUntilVisible(
      find.text('SEO Blog Writing Service'),
      -140,
      scrollable: modScroll,
    );
    final approveBtn = find.widgetWithText(FilledButton, 'Approve').first;
    await tester.scrollUntilVisible(approveBtn, 120, scrollable: modScroll);
    await tester.ensureVisible(approveBtn);
    await tester.pumpAndSettle();
    await tester.tap(approveBtn);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(controller.pendingListings, hasLength(1));
    final nowPending = controller.pendingListings.single;
    expect(
      appState.activeServices.any((s) => s.title != nowPending.title && (s.serviceId == 'svc_1099' || s.title == 'Festive Silk Tailoring')),
      isTrue,
    );

    // Reject remaining pending listing -> hidden from activeServices.
    await tester.drag(modScroll, const Offset(0, 300));
    await tester.pumpAndSettle();
    final rejectBtn = find.widgetWithText(OutlinedButton, 'Reject').first;
    await tester.scrollUntilVisible(rejectBtn, 120, scrollable: modScroll);
    await tester.ensureVisible(rejectBtn);
    await tester.pumpAndSettle();
    final rejectedId = nowPending.serviceId;
    await tester.tap(rejectBtn);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(
      appState.activeServices.any((s) => s.serviceId == rejectedId),
      isFalse,
    );
    expect(
      appState.allServices
          .firstWhere((s) => s.serviceId == rejectedId)
          .status,
      ListingStatus.rejected,
    );
    await tester.drag(modScroll, const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text('Moderation queue is clear'), findsOneWidget);

    // 4. Back to Admin Home.
    final backHomeBtn =
        find.widgetWithText(FilledButton, 'Back to Admin Home');
    await tester.ensureVisible(backHomeBtn);
    await tester.pumpAndSettle();
    await tester.tap(backHomeBtn);
    await tester.pumpAndSettle();
    expect(find.text('Platform KPIs & Queues'), findsOneWidget);

    // Logout button ends admin session and returns to LoginPage.
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(appState.isLoggedIn, isFalse);
    expect(find.byType(LoginPage), findsOneWidget);

    controller.dispose();
    appState.dispose();
  });

  testWidgets(
      'AdminPortalApp starts with zero pre-filled KPIs/queues, preserves all options, and Logout resets to Login',
      (tester) async {
    await tester.pumpWidget(const AdminPortalApp());
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsWidgets);
    expect(find.text('Platform KPIs & Queues'), findsOneWidget);

    // Every KPI option is shown and starts at 0.
    expect(find.text('Total Freelancers'), findsOneWidget);
    expect(find.text('Total Customers'), findsOneWidget);
    expect(find.text('Working Women'), findsOneWidget);
    expect(find.text('Total Users'), findsOneWidget);
    expect(find.text('Total Services'), findsOneWidget);
    expect(find.text('Total Tutorials'), findsOneWidget);
    expect(find.text('Pending Requests'), findsOneWidget);
    expect(find.text('Completed Orders'), findsOneWidget);
    expect(find.text('Ayesha Younas'), findsNothing);
    expect(find.text('Usman Ali'), findsNothing);
    expect(find.text('5'), findsNothing);
    expect(find.text('6'), findsNothing);
    expect(find.text('8'), findsNothing);
    expect(find.text('7'), findsNothing);

    final dashScroll = find
        .descendant(
          of: find.byType(AdminDashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Working Women (0)'),
      160,
      scrollable: dashScroll,
    );
    expect(find.text('Working Women (0)'), findsOneWidget);
    expect(find.text('No active working women yet'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Customers Taking Services (0)'),
      160,
      scrollable: dashScroll,
    );
    expect(find.text('Customers Taking Services (0)'), findsOneWidget);
    expect(find.text('No customer service bookings yet'), findsOneWidget);
    expect(find.textContaining('Registered Customer Accounts'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Open Requests'),
      160,
      scrollable: dashScroll,
    );
    expect(find.text('Pending Verifications'), findsOneWidget);
    expect(find.text('Pending Listings'), findsOneWidget);
    expect(find.text('Open Requests'), findsOneWidget);
    expect(find.text('1'), findsNothing);
    expect(find.text('2'), findsNothing);

    // Users screen shows empty zero-state cleanly.
    await tester.tap(find.text('Users'));
    await tester.pumpAndSettle();
    expect(find.text('No users registered yet'), findsOneWidget);

    // Categories screen still retains all 7 approved categories.
    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(find.text('Stitching'), findsOneWidget);

    // Moderate screen starts at 0 waiting / 0 visible / 0 rejected.
    await tester.tap(find.text('Moderate'));
    await tester.pumpAndSettle();
    expect(find.text('0 Services Waiting'), findsOneWidget);
    expect(find.text('0 Tutorials Waiting'), findsOneWidget);
    expect(find.text('0 Visible Services'), findsOneWidget);

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets(
      'SRS Admin features: Tutorial moderation (Approve Tutorial) & Broadcast Alert work cleanly',
      (tester) async {
    final appState = SkillHerAppState();
    appState.signInWithEmail('admin@skillher.pk');
    final controller = AdminController(appState: appState);

    await tester.pumpWidget(
      SkillHerScope(
        state: appState,
        child: MaterialApp(
          home: AdminPortalShell(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Send a Platform Broadcast from Admin Dashboard.
    final dashScroll = find
        .descendant(
          of: find.byType(AdminDashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Send Broadcast'),
      180,
      scrollable: dashScroll,
    );
    await tester.drag(dashScroll, const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Broadcast'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'SkillHer Policy Update');
    await tester.enterText(fields.at(1), 'All 7 categories active.');
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(
      appState.notifications.any((n) => n.title == 'SkillHer Policy Update'),
      isTrue,
    );

    // Go to Moderate Content -> approve pending tutorial ('Canva Thumbnail Tutorial').
    await tester.tap(find.text('Moderate'));
    await tester.pumpAndSettle();

    final modScroll = find
        .descendant(
          of: find.byType(AdminModerateScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Approve Tutorial'),
      180,
      scrollable: modScroll,
    );
    await tester.drag(modScroll, const Offset(0, -100));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve Tutorial'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(
      appState.activeTutorials
          .any((t) => t.title == 'Canva Thumbnail Tutorial'),
      isTrue,
    );

    controller.dispose();
    appState.dispose();
  });
}

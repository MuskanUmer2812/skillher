import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillher/core/models/skillher_models.dart';
import 'package:skillher/core/state/skillher_app_state.dart';
import 'package:skillher/core/theme/skillher_theme.dart';
import 'package:skillher/features/admin/admin_console_page.dart';
import 'package:skillher/features/chat/chat_list_page.dart';
import 'package:skillher/features/home/models/home_models.dart';
import 'package:skillher/features/learn/learn_page.dart';
import 'package:skillher/features/notifications/notifications_page.dart';
import 'package:skillher/features/profile/profile_page.dart';
import 'package:skillher/features/requests/service_requests_page.dart';
import 'package:skillher/features/services/services_marketplace_page.dart';
import 'package:skillher/main.dart';
import 'package:skillher/widgets/skillher_scope.dart';

void main() {
  testWidgets('UC-01 Admin login routes directly to AdminConsolePage (WF-14)',
      (tester) async {
    await tester.pumpWidget(const SkillHerApp(showOnboarding: false));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'admin@skillher.pk');
    await tester.enterText(fields.at(1), 'admin1234');

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Admin Console'), findsOneWidget);
    expect(find.text('SUPER ADMIN'), findsOneWidget);
  });

  testWidgets('UC-03 & UC-04: LearnPage filters, opens WF-06 Teacher & Chat',
      (tester) async {
    final state = SkillHerAppState();

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: const Scaffold(body: LearnPage()),
        ),
      ),
    );

    expect(find.text('Learn Skills'), findsOneWidget);

    // Filter by PDF Guide and verify PDF tutorial appears.
    await tester.tap(find.text('PDF Guide'));
    await tester.pumpAndSettle();
    expect(find.text('SEO Content Writing Kit'), findsWidgets);

    // Switch to Teachers filter (scroll horizontal ChoiceChip ListView) and open Sara Khan profile (WF-06).
    final horizontalChipScrollable = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is ListView && w.scrollDirection == Axis.horizontal,
      ),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Teachers'),
      120,
      scrollable: horizontalChipScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teachers'));
    await tester.pumpAndSettle();
    expect(find.text('Verified Teachers & Mentors'), findsOneWidget);

    final verticalLearnScrollable = find.descendant(
      of: find.byType(LearnPage),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Sara Khan'),
      150,
      scrollable: verticalLearnScrollable,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sara Khan'));
    await tester.pumpAndSettle();
    expect(find.text('Teacher / Tutor'), findsOneWidget);
    expect(find.text('Message Teacher'), findsOneWidget);

    // Save tutor and initiate chat (WF-11).
    await tester.tap(find.text('Save Tutor'));
    await tester.pump();
    expect(find.text('Saved Tutor ✓'), findsOneWidget);

    await tester.tap(find.text('Message Teacher'));
    await tester.pumpAndSettle();
    expect(find.text('Sara Khan'), findsOneWidget);
    expect(find.text('Mentorship Q&A with Sara'), findsOneWidget);
    expect(find.textContaining('Assalam-o-Alaikum!'), findsOneWidget);
  });

  testWidgets('UC-07: ServicesMarketplacePage sorts & hides FAB for Male user',
      (tester) async {
    final state = SkillHerAppState();
    state.signInWithEmail('usman@skillher.pk');

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: const Scaffold(body: ServicesMarketplacePage()),
        ),
      ),
    );

    expect(find.text('Services Marketplace'), findsOneWidget);
    expect(find.text('Open: M / F'), findsOneWidget);
    // Male customer must NOT see '+ Post Service' FAB (WF-07 rule).
    expect(find.text('Post Service'), findsNothing);

    // Switch to woman provider -> FAB appears.
    state.signInWithEmail('ayesha@skillher.pk');
    await tester.pumpAndSettle();
    expect(find.text('Post Service'), findsOneWidget);
  });

  testWidgets('UC-08: ServiceRequestsPage Accept, Decline & Sent Cancel Guard',
      (tester) async {
    final state = SkillHerAppState();
    // Create real received & sent requests from an initially empty (0) order list.
    state.signInWithEmail('usman@skillher.pk');
    state.submitServiceRequest(
      service: state.activeServices.first,
      preferredDate: '12 Jan 2027',
      requestNote: 'Bridal stitching',
    );
    state.signInWithEmail('ayesha@skillher.pk');
    final saraLogo = state.activeServices.firstWhere(
      (s) => s.title == 'Logo & Brand Kit',
    );
    state.submitServiceRequest(
      service: saraLogo,
      preferredDate: '18 Jan 2027',
      requestNote: 'Boutique logo pack',
    );

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: const ServiceRequestsPage(),
        ),
      ),
    );

    // Received tab shows incoming pending request for Ayesha.
    expect(find.text('Custom Stitching'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(find.text('Mark Done'), findsOneWidget);

    await tester.tap(find.text('Mark Done'));
    await tester.pumpAndSettle();
    expect(find.text('DONE'), findsWidgets);

    // Switch to Sent tab and test Cancel Request on sent Logo & Brand Kit order.
    await tester.tap(find.textContaining('Sent ('));
    await tester.pumpAndSettle();
    expect(find.text('Logo & Brand Kit'), findsOneWidget);
    await tester.tap(find.text('Cancel Request'));
    await tester.pumpAndSettle();
    expect(find.text('CANCELLED'), findsOneWidget);
  });

  testWidgets('UC-09: ChatScreen sends message & NotificationsPage marks read',
      (tester) async {
    final state = SkillHerAppState();
    expect(state.conversations, isEmpty);
    expect(state.notifications, isEmpty);

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: const Scaffold(body: ChatListPage()),
        ),
      ),
    );
    expect(find.textContaining('No conversations yet'), findsOneWidget);

    // Start a real chat & generate a real notification.
    state.openOrCreateConversation(
      peerId: 'u_usman09',
      peerName: 'Usman Ali',
      contextType: 'request',
      contextId: 'req_1',
      contextTitle: 'Re: Custom Stitching',
    );
    state.signInWithEmail('usman@skillher.pk');
    state.submitServiceRequest(
      service: state.activeServices.first,
      preferredDate: '12 Jan 2027',
      requestNote: 'Booking inquiry',
    );
    state.signInWithEmail('ayesha@skillher.pk');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Usman Ali'));
    await tester.pumpAndSettle();
    expect(find.text('Re: Custom Stitching'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'Measurements confirmed, thank you!',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Measurements confirmed, thank you!'), findsOneWidget);

    // Verify NotificationsPage (WF-12) Mark Read action on a fresh navigator root.
    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          key: const ValueKey('notifications_app'),
          theme: SkillHerTheme.lightTheme,
          home: const NotificationsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(state.unreadNotificationsCount, greaterThan(0));
    await tester.tap(find.text('Mark Read'));
    await tester.pumpAndSettle();
    expect(state.unreadNotificationsCount, 0);
  });

  testWidgets('UC-02: ProfilePage updates profile & adds portfolio work',
      (tester) async {
    final state = SkillHerAppState();

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: Scaffold(
            body: ProfilePage(
              onSwitchRoleTap: () {},
              onSignOutTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Ayesha Younas'), findsOneWidget);
    expect(find.text('Rating'), findsNothing);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'Peshawar');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Peshawar'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('+ Add Work'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('+ Add Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Add Work'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Velvet Shawl');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Velvet Shawl'), findsOneWidget);
  });

  testWidgets('UC-10: Admin broadcast & category disable updates active list',
      (tester) async {
    final state = SkillHerAppState();
    state.signInWithEmail('admin@skillher.pk');

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: const AdminConsolePage(),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.campaign_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).at(0),
      'Freelancing Bootcamp',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'Live session this Friday at 4 PM.',
    );
    await tester.tap(find.text('Send Alert'));
    await tester.pumpAndSettle();
    expect(
      state.notifications.any((n) => n.title == 'Freelancing Bootcamp'),
      isTrue,
    );

    // Disable Stitching category and verify stitching services hide from activeServices.
    await tester.tap(find.text('Cats.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1. Stitching'));
    await tester.pumpAndSettle();
    expect(
      state.activeServices.where((s) => s.categoryId == 'stitching'),
      isEmpty,
    );
    expect(SkillHerHomeData.isCategoryAllowed('cooking'), isFalse);
  });

  testWidgets('Separate Freelancer and Client dashboards route independently',
      (tester) async {
    // 1. Login as Client (Usman) via quick chip -> opens CLIENT DASHBOARD.
    await tester.pumpWidget(const SkillHerApp(showOnboarding: false));

    final clientChip = find.text('Client');
    await tester.scrollUntilVisible(
      clientChip,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(clientChip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('CLIENT DASHBOARD'), findsOneWidget);
    expect(find.text('Hire Verified SkillHer Professionals'), findsOneWidget);
    expect(find.text('FREELANCER DASHBOARD'), findsNothing);

    // 2. Login as Freelancer (Ayesha) via quick chip -> opens Service Provider Module.
    await tester.pumpWidget(
      const SkillHerApp(key: ValueKey('freelancer_app'), showOnboarding: false),
    );
    final freelancerChip = find.text('Freelancer');
    await tester.scrollUntilVisible(
      freelancerChip,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(freelancerChip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('SERVICE PROVIDER PORTAL'), findsOneWidget);
    expect(find.text('Total Services'), findsOneWidget);
    expect(find.text('My Services'), findsOneWidget);
    expect(find.text('Client View'), findsNothing);
    expect(find.text('CLIENT DASHBOARD'), findsNothing);
  });

  testWidgets('Admin Team can add Team Admin, delete content & control requests',
      (tester) async {
    final state = SkillHerAppState();
    state.signInWithEmail('usman@skillher.pk');
    state.submitServiceRequest(
      service: state.activeServices.first,
      preferredDate: '12 Jan 2027',
      requestNote: 'Admin cancel test order',
    );
    state.signInWithEmail('admin@skillher.pk');

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: const AdminConsolePage(),
        ),
      ),
    );

    // Add a Team Admin from Users tab.
    await tester.tap(find.text('Users'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Add Team / User'));
    await tester.pumpAndSettle();
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'Wajiha Team Admin');
    await tester.enterText(dialogFields.at(1), 'wajiha.team@skillher.pk');
    await tester.tap(find.text('Create User'));
    await tester.pumpAndSettle();

    expect(find.text('Wajiha Team Admin'), findsOneWidget);
    expect(
      state.allUsers.any(
        (u) => u.email == 'wajiha.team@skillher.pk' && u.isAdmin,
      ),
      isTrue,
    );

    // Control Requests & Delete Service from Content tab.
    await tester.tap(find.text('Content'));
    await tester.pumpAndSettle();
    final initialServiceCount = state.allServices.length;
    await tester.tap(find.byTooltip('Delete Service').first);
    await tester.pumpAndSettle();
    expect(state.allServices.length, initialServiceCount - 1);

    await tester.tap(find.textContaining('Requests ('));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel').first);
    await tester.pumpAndSettle();
    expect(
      state.allRequests.any((r) => r.status == RequestStatus.cancelled),
      isTrue,
    );
  });
}

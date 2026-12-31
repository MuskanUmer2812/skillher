import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillher/core/state/skillher_app_state.dart';
import 'package:skillher/features/customer/models/customer_models.dart';
import 'package:skillher/features/customer/screens/customer_profile_screen.dart';
import 'package:skillher/features/customer/screens/customer_requests_screens.dart';
import 'package:skillher/features/customer/screens/customer_service_detail_screen.dart';
import 'package:skillher/features/customer/screens/customer_services_screen.dart';
import 'package:skillher/features/customer/screens/customer_shell_screen.dart';
import 'package:skillher/features/customer/services/customer_controller.dart';
import 'package:skillher/features/customer/services/customer_repository.dart';
import 'package:skillher/main.dart';
import 'package:skillher/widgets/skillher_scope.dart';

void main() {
  test('CustomerSkillCategories keeps 7 SRS skills and blocks Cooking/Baking',
      () {
    expect(CustomerSkillCategories.all, hasLength(7));
    expect(CustomerSkillCategories.isAllowed('Mehndi'), isTrue);
    expect(CustomerSkillCategories.isAllowed('Stitching'), isTrue);
    expect(CustomerSkillCategories.isAllowed('Baking'), isFalse);
    expect(CustomerSkillCategories.isAllowed('Cooking'), isFalse);
    expect(CustomerSkillCategories.isAllowed('Recipe'), isFalse);
  });

  testWidgets(
      'App opens cleanly in Customer Guest Mode with 7 Categories and empty Featured & Popular services sections',
      (tester) async {
    await tester.pumpWidget(const SkillHerApp());
    await tester.pumpAndSettle();

    expect(find.text('Guest Mode'), findsOneWidget);
    expect(find.text('Discover Verified Women Talent'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Mehndi'), findsOneWidget);
    expect(find.text('Stitching'), findsOneWidget);
    expect(find.text('Baking'), findsNothing);
    expect(find.text('Cooking'), findsNothing);
    expect(find.text('Custom Bridal Stitching'), findsNothing);
    expect(find.text('Ayesha Younas'), findsNothing);

    final mainList = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Featured Services'),
      200,
      scrollable: mainList,
    );
    expect(find.text('Featured Services'), findsOneWidget);
    expect(find.text('No featured services yet'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Popular Services'),
      200,
      scrollable: mainList,
    );
    expect(find.text('Popular Services'), findsOneWidget);
    expect(find.text('No popular services yet'), findsOneWidget);

    // Switching to Services keeps All Categories names cleanly without pre-filled work.
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('All Categories'), findsOneWidget);
    expect(find.text('0 services found'), findsOneWidget);
    expect(find.text('No services added yet'), findsOneWidget);
    expect(find.text('Custom Bridal Stitching'), findsNothing);

    // Verify 5 bottom tabs exist.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('My Requests'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets(
      'Guest can browse Services filter by Category & City, open Service Detail + Provider Portfolio',
      (tester) async {
    await tester.pumpWidget(
      SkillHerScope(
        state: SkillHerAppState(),
        child: MaterialApp(
          home: CustomerShellScreen(
            repository: SampleCustomerRepository(
              simulatedDelay: Duration.zero,
              preloadSampleData: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();

    expect(find.text('All Categories'), findsOneWidget);
    expect(find.text('Custom Bridal Stitching'), findsWidgets);

    // Filter by Mehndi category.
    final mehndiChip = find.descendant(
      of: find.byType(CustomerServicesScreen),
      matching: find.text('Mehndi'),
    );
    await tester.ensureVisible(mehndiChip.first);
    await tester.tap(mehndiChip.first);
    await tester.pumpAndSettle();

    expect(find.text('1 service found'), findsOneWidget);
    expect(find.text('Bridal & Festive Mehndi Art'), findsOneWidget);

    // Open service detail.
    await tester.tap(find.text('Bridal & Festive Mehndi Art').first);
    await tester.pumpAndSettle();

    expect(find.byType(CustomerServiceDetailScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Portfolio Showcase'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Service Provider Profile'), findsOneWidget);
    expect(find.text('Portfolio Showcase'), findsOneWidget);
    expect(find.text('At Home'), findsWidgets);
    expect(find.text('Request Service'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
  });

  testWidgets(
      'Guest cannot access My Requests, Chat, Profile, Learn, Request Service, or Chat without login; registering returns Customer back to exact Service Detail',
      (tester) async {
    await tester.pumpWidget(
      SkillHerScope(
        state: SkillHerAppState(),
        child: MaterialApp(
          home: CustomerShellScreen(
            repository: SampleCustomerRepository(
              simulatedDelay: Duration.zero,
              preloadSampleData: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Tapping My Requests as Guest prompts auth.
    await tester.tap(find.text('My Requests'));
    await tester.pumpAndSettle();
    expect(find.text('SkillHer Customer Access'), findsOneWidget);
    expect(
      find.textContaining(RegExp('register ya login', caseSensitive: false)),
      findsWidgets,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();

    // 2. Tapping Chat tab as Guest prompts auth.
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.text('SkillHer Customer Access'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 3. Tapping Profile tab as Guest prompts auth.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('SkillHer Customer Access'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 4. Open Services -> Custom Bridal Stitching -> tap Request Service as Guest.
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom Bridal Stitching').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Request Service'));
    await tester.pumpAndSettle();
    expect(find.text('SkillHer Customer Access'), findsOneWidget);

    // 5. Register as a Male Customer (role fixed Customer).
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Usman Raza',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'usman.buyer@skillher.pk',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'pass1234',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'pass1234',
    );

    final maleChip = find.text('Male');
    await tester.scrollUntilVisible(
      maleChip,
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(maleChip);
    await tester.pumpAndSettle();

    final submitReg = find.text('Register & Continue');
    await tester.scrollUntilVisible(
      submitReg,
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(submitReg);
    await tester.pumpAndSettle();

    // Must return right back to the exact Service Detail page!
    expect(find.byType(CustomerServiceDetailScreen), findsOneWidget);
    expect(find.text('Custom Bridal Stitching'), findsWidgets);
  });

  testWidgets(
      'Logged-in Customer can submit Request, advance status Pending -> Accepted -> In Progress -> Delivered -> Completed, chat with Provider, and Sign Out back to Guest Mode',
      (tester) async {
    final appState = SkillHerAppState();
    final repo = SampleCustomerRepository(
      simulatedDelay: Duration.zero,
      preloadSampleData: true,
    );

    await tester.pumpWidget(
      SkillHerScope(
        state: appState,
        child: MaterialApp(
          home: CustomerShellScreen(
            repository: repo,
            initialSession: const CustomerUserSession(
              userId: 'cust_test_01',
              fullName: 'Sara Khalid',
              email: 'sara@skillher.pk',
              genderLabel: 'Female',
              city: 'Lahore',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open Custom Bridal Stitching from Services.
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom Bridal Stitching').first);
    await tester.pumpAndSettle();

    // Tap Request Service -> opens Booking Form.
    await tester.tap(find.text('Request Service'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerRequestFormScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your Message / Requirements'),
      'Need 3 embroidered suits stitched neatly by Friday.',
    );
    final submitBtn = find.text('Submit Request');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Return to shell & go to My Requests.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Requests'));
    await tester.pumpAndSettle();

    expect(find.text('Custom Bridal Stitching'), findsWidgets);
    expect(find.text('Pending'), findsWidgets);

    Future<void> tapRequestAction(String label) async {
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      final finder = find.text(label);
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    // Advance Pending -> Accepted (unlocks Chat).
    await tapRequestAction('Demo: Provider Accept');
    expect(find.text('Accepted'), findsWidgets);
    expect(find.text('Chat with Provider'), findsOneWidget);

    // Advance Accepted -> In Progress -> Delivered -> Completed.
    await tapRequestAction('Demo: Mark In Progress');
    await tapRequestAction('Demo: Mark Delivered');
    await tapRequestAction('Demo: Mark Completed');
    expect(find.text('Completed'), findsWidgets);

    // Open Chat with Provider & send a message.
    await tapRequestAction('Chat with Provider');
    await tester.enterText(
      find.widgetWithText(TextField, 'Write a message...'),
      'Assalam o Alaikum, measurements confirm kar dein.',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(
      find.text('Assalam o Alaikum, measurements confirm kar dein.'),
      findsOneWidget,
    );

    // Go back & Sign Out from Profile tab -> returns to Guest Mode.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sara Khalid'), findsOneWidget);

    final signOutBtn = find.text('Sign Out (Switch to Guest Mode)');
    await tester.scrollUntilVisible(
      signOutBtn,
      200,
      scrollable: find.descendant(
        of: find.byType(CustomerProfileScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(signOutBtn);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Guest Mode'), findsOneWidget);
  });

  test('CustomerController enforces login for submitBookingRequest & sendChatMessage',
      () async {
    final repo = SampleCustomerRepository(
      simulatedDelay: Duration.zero,
      preloadSampleData: true,
    );
    final controller = CustomerController(repository: repo);
    await controller.initialize();

    final service = controller.featuredServices.first;
    final blockedReq = await controller.submitBookingRequest(
      service: service,
      message: 'Please book this service.',
      preferredDate: 'Tomorrow',
      budgetPkr: service.pricePkr,
    );
    expect(blockedReq.ok, isFalse);

    final blockedChat = await controller.sendChatMessage(
      chatId: 'any_chat',
      text: 'Hello',
    );
    expect(blockedChat.ok, isFalse);

    controller.dispose();
  });
}

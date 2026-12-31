import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillher/core/state/skillher_app_state.dart';
import 'package:skillher/core/theme/skillher_theme.dart';
import 'package:skillher/features/admin/admin_console_page.dart';
import 'package:skillher/features/auth/login_page.dart';
import 'package:skillher/features/auth/register_page.dart';
import 'package:skillher/features/create/create_listing_page.dart';
import 'package:skillher/features/home/home_page.dart';
import 'package:skillher/features/home/models/home_models.dart';
import 'package:skillher/main.dart';
import 'package:skillher/widgets/skillher_scope.dart';

void main() {
  testWidgets('WF-01 Onboarding opens and navigates to WF-02 Login',
      (tester) async {
    await tester.pumpWidget(
      const SkillHerApp(startInGuestMode: false, showOnboarding: true),
    );

    expect(find.text('SkillHer'), findsOneWidget);
    expect(find.text('Build Skills. Grow Income.'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Already have an account? Login'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Voice Guide'), findsOneWidget);
    expect(find.text('EN'), findsNothing);
    expect(find.text('اردو'), findsNothing);
  });

  testWidgets('WF-02 Login validates fields, toggles password & Voice Guide',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SkillHerTheme.lightTheme,
        home: const LoginPage(),
      ),
    );

    await tester.tap(find.text('Voice Guide'));
    await tester.pump();
    expect(
      find.textContaining('Enter your email and 8-character password'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('WF-03 Register enforces male role rules & creates account',
      (tester) async {
    final state = SkillHerAppState();
    String? registeredEmail;

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: RegisterPage(
            onRegistered: (email) => registeredEmail = email,
          ),
        ),
      ),
    );

    final createBtn = find.widgetWithText(FilledButton, 'Create Account');
    await tester.scrollUntilVisible(
      createBtn,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pump();
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Usman Ali');
    await tester.enterText(fields.at(1), 'usman.new@skillher.pk');
    await tester.enterText(fields.at(2), '+92 300 1234567');
    await tester.enterText(fields.at(3), 'password123');
    await tester.enterText(fields.at(4), 'mismatch123');

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pump();
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(fields.at(4), 'password123');

    // Selecting Female prompts for Freelancer or Client.
    await tester.ensureVisible(find.text('Female'));
    expect(find.byIcon(Icons.female_rounded), findsNothing);
    expect(find.byIcon(Icons.male_rounded), findsNothing);
    await tester.tap(find.text('Female'));
    await tester.pumpAndSettle();
    expect(find.text('Freelancer'), findsOneWidget);
    expect(find.text('Client'), findsOneWidget);

    // Selecting Male asks for age and blocks under-18 access.
    await tester.ensureVisible(find.text('Male'));
    await tester.tap(find.text('Male'));
    await tester.pumpAndSettle();

    final ageField = find.byType(TextFormField).at(5);
    await tester.ensureVisible(ageField);
    await tester.enterText(ageField, '16');
    await tester.pump();
    expect(find.textContaining('Under 18'), findsOneWidget);

    await tester.scrollUntilVisible(
      createBtn,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pump();
    expect(
      find.text('Access denied: Users under 18 cannot access SkillHer'),
      findsOneWidget,
    );
    expect(registeredEmail, isNull);

    // 18+ Male user is permitted and registered as Customer.
    await tester.ensureVisible(ageField);
    await tester.enterText(ageField, '22');
    await tester.pump();
    expect(find.textContaining('Role: Customer'), findsOneWidget);

    await tester.scrollUntilVisible(
      createBtn,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(registeredEmail, 'usman.new@skillher.pk');
    expect(state.currentUser.phone, '+92 300 1234567');
    expect(state.currentUser.age, 22);
    expect(state.currentUser.roles, contains(SkillHerRole.customer));
    expect(state.currentUser.roles, isNot(contains(SkillHerRole.provider)));
  });

  testWidgets('WF-03 Female registration assigns Freelancer or Client role',
      (tester) async {
    final state = SkillHerAppState();
    String? registeredEmail;

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: RegisterPage(
            onRegistered: (email) => registeredEmail = email,
          ),
        ),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sana Khan');
    await tester.enterText(fields.at(1), 'sana.freelancer@skillher.pk');
    await tester.enterText(fields.at(2), '+92 311 9876543');
    await tester.enterText(fields.at(3), 'password123');
    await tester.enterText(fields.at(4), 'password123');

    await tester.ensureVisible(find.text('Female'));
    expect(find.byIcon(Icons.female_rounded), findsNothing);
    expect(find.byIcon(Icons.male_rounded), findsNothing);
    await tester.tap(find.text('Female'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Freelancer'));
    await tester.tap(find.text('Freelancer'));
    await tester.pump();

    final createBtn = find.widgetWithText(FilledButton, 'Create Account');
    await tester.scrollUntilVisible(
      createBtn,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(registeredEmail, 'sana.freelancer@skillher.pk');
    expect(state.currentUser.roles, contains(SkillHerRole.provider));
    expect(state.activeRole, SkillHerRole.provider);

    // Also verify Client option maps Female account to Client dashboard role.
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(1), 'sana.client@skillher.pk');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Client'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(registeredEmail, 'sana.client@skillher.pk');
    expect(state.currentUser.roles, <SkillHerRole>[SkillHerRole.customer]);
    expect(state.currentUser.isClientPortalUser, isTrue);
  });

  testWidgets(
      'WF-04 HomePage navigates from Login, enforces 7 categories & Urdu toggle',
      (tester) async {
    await tester.pumpWidget(const SkillHerApp(showOnboarding: false));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'usman@skillher.pk');
    await tester.enterText(fields.at(1), 'secret123');

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Assalam-o-Alaikum,'), findsOneWidget);
    expect(find.text('Usman'), findsOneWidget);
    expect(find.text('Voice Guide'), findsNothing);
    expect(find.text('Cooking'), findsNothing);
    expect(SkillHerHomeData.allowedCategories.length, 7);

    // Toggle EN -> اردو RTL and back to EN.
    await tester.tap(find.text('اردو'));
    await tester.pump();
    expect(find.text('السلام علیکم،'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(find.text('سلائی'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 260));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EN'));
    await tester.pump();

    // Switch across the 5 bottom tabs (Home, Learn, Services, Chat, Profile).
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Learn Skills'), findsOneWidget);

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Services Marketplace'), findsOneWidget);
    expect(find.text('Open: M / F'), findsOneWidget);

    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.text('Messages'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets('WF-04 -> WF-08 3-tap booking flow works end-to-end',
      (tester) async {
    final state = SkillHerAppState();
    state.signInWithEmail('usman@skillher.pk');

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: const HomePage(
            userEmail: 'usman@skillher.pk',
            initialRole: SkillHerRole.customer,
            forcedPortal: SkillHerPortal.client,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stitching'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Custom Stitching'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom Stitching'));
    await tester.pumpAndSettle();

    expect(find.text('Service Details'), findsOneWidget);
    await tester.tap(find.text('Request Service'));
    await tester.pumpAndSettle();

    expect(find.text('2 formal suits'), findsOneWidget);
    await tester.tap(find.text('2 formal suits'));
    await tester.pump();
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Request sent for "Custom Stitching"'),
      findsOneWidget,
    );
  });

  testWidgets('WF-13 CreateListing blocks Cooking & WF-14 Admin moderates',
      (tester) async {
    final state = SkillHerAppState();

    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: const CreateListingPage(initialIsService: true),
        ),
      ),
    );

    // Attempt to create a Cooking listing -> must be blocked by SRS rule.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Home Cooking Service');
    await tester.enterText(fields.at(2), 'Biryani & snacks');
    await tester.scrollUntilVisible(
      find.text('Submit for Review'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit for Review'));
    await tester.pump();
    expect(
      find.text('Cooking / Recipe / Baking content is excluded by SRS.'),
      findsOneWidget,
    );

    // Now test WF-14 Admin Console moderation approval.
    await tester.pumpWidget(
      SkillHerScope(
        state: state,
        child: MaterialApp(
          theme: SkillHerTheme.lightTheme,
          home: const AdminConsolePage(),
        ),
      ),
    );

    expect(find.text('Admin Console'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Moderation Queue (2 Pending)'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Moderation Queue (2 Pending)'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Approve').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Moderation Queue (1 Pending)'),
      -120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Moderation Queue (1 Pending)'), findsOneWidget);
  });

  testWidgets('Super Admin Panel supports desktop sidebar, users & categories',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = SkillHerAppState();
    state.signInWithEmail('usman@skillher.pk');
    state.submitServiceRequest(
      service: state.activeServices.first,
      preferredDate: '12 Jan 2027',
      requestNote: 'Order oversight check',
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

    expect(find.text('SUPER ADMIN'), findsOneWidget);
    expect(find.text('SUPER ADMIN COMMAND CENTER'), findsOneWidget);
    expect(find.text('7 Allowed Categories Distribution'), findsOneWidget);
    expect(find.text('View All'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('View All'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();
    expect(find.text('Platform Content & Requests Oversight'), findsOneWidget);
    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();

    // Switch to Users tab and filter by Male.
    await tester.tap(find.text('Users'));
    await tester.pumpAndSettle();
    expect(find.text('Ayesha Younas'), findsOneWidget);
    await tester.tap(find.text('Male'));
    await tester.pumpAndSettle();
    expect(find.text('Usman Ali'), findsOneWidget);
    expect(find.text('Ayesha Younas'), findsNothing);

    // Switch to Cats. tab and verify Cooking block.
    await tester.tap(find.text('Cats.'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Rule Active: "Cooking" category blocked'),
      findsOneWidget,
    );
    await tester.tap(find.text('Add Cat.'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Cooking');
    await tester.tap(find.text('Check Rule'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('strictly prohibited'),
      findsOneWidget,
    );

    // Switch to Content tab and verify Requests sub-tab.
    await tester.tap(find.text('Content'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Requests ('));
    await tester.pumpAndSettle();
    expect(find.text('Custom Stitching'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillher/core/models/skillher_models.dart';
import 'package:skillher/features/service_provider/models/provider_models.dart';
import 'package:skillher/features/service_provider/screens/provider_profile_screen.dart';
import 'package:skillher/features/service_provider/screens/provider_shell_screen.dart';
import 'package:skillher/features/service_provider/services/provider_controller.dart';
import 'package:skillher/features/service_provider/services/provider_repository.dart';

void main() {
  test('Starts at zero counts and advances real order lifecycle accurately',
      () async {
    final repo = SampleServiceProviderRepository();
    final ctrl = ServiceProviderController(
      repository: repo,
      providerId: 'u_ayesha01',
    );
    await ctrl.initialize();

    expect(ctrl.profile, isNotNull);
    expect(ctrl.profile!.rating, 0.0);
    expect(ctrl.profile!.ratingCount, 0);
    expect(ctrl.profile!.portfolio, isEmpty);
    expect(ctrl.totalServicesCount, 0);
    expect(ctrl.activeServicesCount, 0);
    expect(ctrl.pendingRequestsCount, 0);
    expect(ctrl.activeOrdersCount, 0);
    expect(ctrl.completedOrdersCount, 0);
    expect(ctrl.chats, isEmpty);

    // Simulate a customer sending a real request.
    await ctrl.addIncomingRequest(
      const ServiceRequestOrder(
        requestId: 'req_1',
        providerId: 'u_ayesha01',
        customerId: 'cust_hina',
        customerName: 'Hina Tariq',
        customerMessage: 'Need custom formal stitching.',
        serviceId: 'srv_1',
        serviceTitle: 'Velvet Shawl Embroidery',
        dateLabel: '12 Jan 2027',
        budgetPkr: 3200,
        status: OrderLifecycleStatus.pending,
      ),
    );
    expect(ctrl.pendingRequestsCount, 1);

    // Order state progression: Pending -> Accepted -> In Progress -> Delivered -> Completed.
    final acceptRes = await ctrl.updateOrderLifecycle(
      requestId: 'req_1',
      nextStatus: OrderLifecycleStatus.accepted,
    );
    expect(acceptRes.ok, isTrue);
    expect(ctrl.pendingRequestsCount, 0);
    expect(ctrl.activeOrdersCount, 1);
    expect(ctrl.findChatForRequest('req_1'), isNotNull);

    expect(
      (await ctrl.updateOrderLifecycle(
        requestId: 'req_1',
        nextStatus: OrderLifecycleStatus.inProgress,
      ))
          .ok,
      isTrue,
    );
    expect(
      (await ctrl.updateOrderLifecycle(
        requestId: 'req_1',
        nextStatus: OrderLifecycleStatus.delivered,
      ))
          .ok,
      isTrue,
    );
    expect(
      (await ctrl.updateOrderLifecycle(
        requestId: 'req_1',
        nextStatus: OrderLifecycleStatus.completed,
      ))
          .ok,
      isTrue,
    );
    expect(ctrl.activeOrdersCount, 0);
    expect(ctrl.completedOrdersCount, 1);

    ctrl.dispose();
  });

  testWidgets('Males are blocked from accessing Service Provider module',
      (tester) async {
    var signedOut = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ServiceProviderShellScreen(
          providerId: 'u_usman09',
          providerName: 'Usman Ali',
          gender: UserGender.male,
          onSignOut: () => signedOut = true,
        ),
      ),
    );

    expect(find.text('Women-Only Service Provider Access'), findsOneWidget);
    expect(find.text('Switch to Customer Mode'), findsNothing);
    await tester.tap(find.text('Back to Sign In'));
    expect(signedOut, isTrue);
  });

  testWidgets(
      'Service Provider 5-tab workflow starts cleanly at 0 and handles Services, Requests, Chat & Profile',
      (tester) async {
    final repo = SampleServiceProviderRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: ServiceProviderShellScreen(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Dashboard Home starts with 0 services, 0 requests, 0 orders, 0.0 rating
    // and contains no Customer/Client view switch button.
    expect(find.text('SERVICE PROVIDER PORTAL'), findsOneWidget);
    expect(find.text('Client View'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Services'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Ayesha Younas'), findsOneWidget);
    expect(find.text('0.0 (0)'), findsOneWidget);
    expect(find.text('Total Services'), findsOneWidget);
    expect(find.text('Pending Requests'), findsOneWidget);
    expect(find.text('Active Orders'), findsOneWidget);
    expect(find.text('Completed Orders'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(4));

    await tester.scrollUntilVisible(
      find.text('Edit Profile'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Add Service'), findsOneWidget);
    expect(find.text('View Requests'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);

    // 2. My Services starts with 0 Active • 0 Total, then publishes & pauses a service.
    await tester.tap(find.text('My Services'));
    await tester.pumpAndSettle();
    expect(find.text('0 Active • 0 Total'), findsOneWidget);
    expect(find.text('No services published yet'), findsOneWidget);

    await tester.tap(find.text('Add New Service').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Velvet Shawl Embroidery',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '3200');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'Hand-stitched mirror & resham floral borders.',
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Publish Service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publish Service'));
    await tester.pumpAndSettle();

    expect(find.text('Velvet Shawl Embroidery'), findsOneWidget);
    expect(find.text('1 Active • 1 Total'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pause').first);
    await tester.pumpAndSettle();
    expect(find.text('Activate'), findsOneWidget);
    expect(find.text('0 Active • 1 Total'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // 3. Requests starts clean without pre-filled counts; test incoming request -> Accept.
    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Declined'), findsOneWidget);
    expect(find.text('No Pending requests'), findsOneWidget);

    // Simulate incoming customer request arriving in real time via Firestore stream:
    await repo.receiveIncomingRequest(
      const ServiceRequestOrder(
        requestId: 'req_live_1',
        providerId: 'u_ayesha01',
        customerId: 'cust_hina',
        customerName: 'Hina Tariq',
        customerMessage: 'Need bridal shawl embroidery.',
        serviceId: 'srv_1',
        serviceTitle: 'Velvet Shawl Embroidery',
        dateLabel: '14 Jan 2027',
        budgetPkr: 3500,
        status: OrderLifecycleStatus.pending,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hina Tariq'), findsOneWidget);
    await tester.tap(find.text('Accept').first);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // 4. Chat tab: open accepted order chat -> advance order status & send message.
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.text('Hina Tariq'), findsOneWidget);
    await tester.tap(find.text('Hina Tariq'));
    await tester.pumpAndSettle();

    expect(find.text('Start Work'), findsOneWidget);
    expect(find.text('Mark as Delivered'), findsOneWidget);
    expect(find.text('Mark as Completed'), findsOneWidget);

    await tester.tap(find.text('Start Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as Delivered'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Your bridal suit is ready and delivered!',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Your bridal suit is ready and delivered!'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // 5. Profile tab: starts with Portfolio (0), edit & add portfolio increases completion %.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile Completion'), findsOneWidget);

    final profileScroll = find.descendant(
      of: find.byType(ProviderProfileScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Add Work'),
      150,
      scrollable: profileScroll.first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Portfolio (0)'), findsOneWidget);
    await tester.tap(find.text('Add Work'));
    await tester.pumpAndSettle();
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(dialogFields.at(0), 'Pearl Dupatta Border');
    await tester.enterText(
      dialogFields.at(1),
      'Hand-stitched organza edge with pearls.',
    );
    await tester.tap(find.text('Add Portfolio'));
    await tester.pumpAndSettle();
    expect(find.text('Pearl Dupatta Border'), findsOneWidget);
    expect(find.text('Portfolio (1)'), findsOneWidget);
  });
}

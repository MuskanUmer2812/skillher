import 'package:flutter_test/flutter_test.dart';
import 'package:skillher/core/models/skillher_models.dart';
import 'package:skillher/core/state/skillher_app_state.dart';
import 'package:skillher/features/home/models/home_models.dart';

void main() {
  group('SRS Scope & Category Validation Rules (Pages 2, 6, 8, 10)', () {
    test('Allow-list contains exactly 7 approved categories in order', () {
      expect(SkillHerHomeData.allowedCategories.length, 7);
      expect(
        SkillHerHomeData.allowedCategories.map((c) => c.id).toList(),
        <String>[
          'stitching',
          'makeup-beauty',
          'graphic-design',
          'content-writing',
          'digital-marketing',
          'web-development',
          'freelancing',
        ],
      );
    });

    test('Cooking / Recipe / Baking are strictly blocked across all layers', () {
      expect(SkillHerHomeData.isCategoryAllowed('cooking'), isFalse);
      expect(SkillHerHomeData.isCategoryAllowed('Home Cooking'), isFalse);
      expect(SkillHerHomeData.isCategoryAllowed('baking'), isFalse);
      expect(SkillHerHomeData.isCategoryAllowed('Recipe Guide'), isFalse);
      expect(SkillHerHomeData.isCategoryAllowed('stitching'), isTrue);

      final state = SkillHerAppState();
      expect(
        state.submitNewService(
          title: 'Biryani Cooking',
          categoryId: 'stitching',
          priceMinPkr: 1500,
          deliveryMode: 'Home / Local',
          description: 'Food delivery',
        ),
        contains('Blocked'),
      );
      expect(
        state.submitNewTutorial(
          title: 'Cake Baking Class',
          categoryId: 'graphic-design',
          durationLabel: '20 mins',
          resourceType: 'Video',
          level: 'Beginner',
          description: 'Baking',
        ),
        contains('Blocked'),
      );
      expect(
        state.addPortfolioItem(
          title: 'Cooking Recipe Book',
          description: 'Recipes',
          categoryId: 'stitching',
          mediaType: 'pdf',
        ),
        contains('excluded'),
      );
      expect(state.tryAddCategory('Cooking'), contains('prohibited'));
    });
  });

  group('SRS Actor Roles, Dual-Role Women & Suspension Guard (UC-01, UC-10)',
      () {
    test('Women support multi-roles while Male accounts default to Customer',
        () {
      final state = SkillHerAppState();

      final errFemale = state.registerAccount(
        fullName: 'Hina Bibi',
        email: 'hina@skillher.pk',
        gender: UserGender.female,
        selectedRoles: <SkillHerRole>[
          SkillHerRole.learner,
          SkillHerRole.provider,
          SkillHerRole.teacher,
        ],
      );
      expect(errFemale, isNull);
      expect(state.currentUser.roles.length, 3);
      expect(state.currentUser.isWomanProvider, isTrue);
      expect(state.currentUser.isTeacher, isTrue);

      final errMale = state.registerAccount(
        fullName: 'Bilal Khan',
        email: 'bilal@skillher.pk',
        gender: UserGender.male,
        selectedRoles: <SkillHerRole>[
          SkillHerRole.provider,
          SkillHerRole.customer,
        ],
      );
      expect(errMale, isNull);
      expect(state.currentUser.roles, <SkillHerRole>[SkillHerRole.customer]);
      expect(state.currentUser.isWomanProvider, isFalse);

      // Male user cannot publish a provider service listing.
      expect(
        state.submitNewService(
          title: 'Logo Design',
          categoryId: 'graphic-design',
          priceMinPkr: 2000,
          deliveryMode: 'Remote',
          description: 'Logos',
        ),
        contains('Only woman Service Providers'),
      );
    });

    test('Suspended user (isActive == false) is blocked from signing in', () {
      final state = SkillHerAppState();
      state.toggleUserActive('u_usman09');

      final loginError = state.signInWithEmail('usman@skillher.pk');
      expect(loginError, contains('suspended'));
    });
  });

  group('SRS Flowcharts 1B & 1C: State Machine & Moderation Queue', () {
    test('ServiceRequest enforces valid SRS status transitions', () {
      expect(
        RequestStatus.pending.canTransitionTo(RequestStatus.accepted),
        isTrue,
      );
      expect(
        RequestStatus.pending.canTransitionTo(RequestStatus.rejected),
        isTrue,
      );
      expect(
        RequestStatus.pending.canTransitionTo(RequestStatus.cancelled),
        isTrue,
      );
      expect(
        RequestStatus.pending.canTransitionTo(RequestStatus.completed),
        isFalse,
      );
      expect(
        RequestStatus.accepted.canTransitionTo(RequestStatus.inProgress),
        isTrue,
      );
      expect(
        RequestStatus.accepted.canTransitionTo(RequestStatus.completed),
        isTrue,
      );
      expect(
        RequestStatus.accepted.canTransitionTo(RequestStatus.cancelled),
        isTrue,
      );
      expect(
        RequestStatus.completed.canTransitionTo(RequestStatus.pending),
        isFalse,
      );
      expect(
        RequestStatus.rejected.canTransitionTo(RequestStatus.accepted),
        isFalse,
      );
    });

    test('Flowchart 1C: New service starts pending_review until Admin approves',
        () {
      final state = SkillHerAppState();
      final initialActiveCount = state.activeServices.length;
      final initialPendingCount = state.pendingServices.length;

      final err = state.submitNewService(
        title: 'Custom Mehndi Art',
        categoryId: 'makeup-beauty',
        priceMinPkr: 2500,
        deliveryMode: 'Home / Local',
        description: 'Bridal mehndi designs',
      );
      expect(err, isNull);
      expect(state.pendingServices.length, initialPendingCount + 1);
      expect(state.activeServices.length, initialActiveCount);

      final pendingId = state.pendingServices.first.serviceId;
      state.moderateService(pendingId, true);

      expect(state.pendingServices.length, initialPendingCount);
      expect(state.activeServices.length, initialActiveCount + 1);
      expect(
        state.activeServices.any((s) => s.serviceId == pendingId),
        isTrue,
      );
    });

    test('Flowchart 1B & UC-12: Accept opens chat, Complete enables review', () {
      final state = SkillHerAppState();
      expect(state.allRequests, isEmpty);
      expect(state.notifications, isEmpty);
      expect(state.conversations, isEmpty);

      // Customer submits a real booking request starting from 0 orders.
      state.signInWithEmail('usman@skillher.pk');
      state.submitServiceRequest(
        service: state.activeServices.first,
        preferredDate: '12 Jan 2027',
        requestNote: 'Need 2 stitched suits',
      );
      final reqId = state.allRequests.first.requestId;

      // Provider accepts and completes it.
      state.signInWithEmail('ayesha@skillher.pk');
      state.updateRequestStatus(reqId, RequestStatus.accepted);
      final acceptedReq =
          state.allRequests.firstWhere((r) => r.requestId == reqId);
      expect(acceptedReq.status, RequestStatus.accepted);
      expect(state.conversations, isNotEmpty);

      // Complete and attach Phase 2 review + payment ref.
      state.updateRequestStatus(reqId, RequestStatus.completed);
      state.submitRequestReviewAndPayment(
        requestId: reqId,
        rating: 5,
        comment: 'Excellent finishing!',
        paymentNote: 'EasyPaisa Ref #9981',
      );
      final completedReq =
          state.allRequests.firstWhere((r) => r.requestId == reqId);
      expect(completedReq.status, RequestStatus.completed);
      expect(completedReq.rating, 5);
      expect(completedReq.paymentNote, 'EasyPaisa Ref #9981');
      expect(state.activeServices.first.orderCount, 1);
      expect(state.activeServices.first.ratingAvg, 5.0);
    });
  });
}

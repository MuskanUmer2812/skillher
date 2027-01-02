import 'package:flutter/material.dart';

import '../../../core/models/skillher_models.dart';
import '../../../core/state/skillher_app_state.dart';
import '../../home/models/home_models.dart';
import '../models/admin_models.dart';

/// Offline Administrator controller backed by the existing [SkillHerAppState].
/// Covers all SRS Administration (`UC-10`, `Flowchart 1C`, `WF-14`, `WF-15`)
/// capabilities: Total Freelancers/Customers, Working Women directory, Customer
/// booking details, User Governance, Category Guard (7 allowed, no Cooking),
/// Service + Tutorial Moderation, Request oversight, and Broadcast alerts.
class AdminController extends ChangeNotifier {
  AdminController({
    required SkillHerAppState appState,
    bool? overrideAdminAccess,
  })  : _appState = appState,
        _overrideAdminAccess = overrideAdminAccess {
    _appState.addListener(_onAppStateChanged);
    _initCategories();
  }

  final SkillHerAppState _appState;
  final bool? _overrideAdminAccess;

  final List<AdminCategoryItem> _categories = <AdminCategoryItem>[];
  String _userSearchQuery = '';
  AdminUserRoleFilter _roleFilter = AdminUserRoleFilter.all;
  String? _lastCategoryBlockedMessage;

  void _initCategories() {
    const mapping = <({String id, String stateId, String name})>[
      (id: 'cat_stitching', stateId: 'stitching', name: 'Stitching'),
      (id: 'cat_makeup', stateId: 'makeup-beauty', name: 'Makeup'),
      (id: 'cat_mehndi', stateId: 'makeup-beauty', name: 'Mehndi'),
      (
        id: 'cat_graphic',
        stateId: 'graphic-design',
        name: 'Graphic Design',
      ),
      (id: 'cat_tutoring', stateId: 'content-writing', name: 'Tutoring'),
      (id: 'cat_webdev', stateId: 'web-development', name: 'Web Dev'),
      (id: 'cat_freelancing', stateId: 'freelancing', name: 'Freelancing'),
    ];

    for (final item in mapping) {
      _categories.add(
        AdminCategoryItem(
          id: item.id,
          stateCategoryId: item.stateId,
          name: item.name,
          isEnabled: _appState.isCategoryEnabled(item.stateId),
        ),
      );
    }
  }

  void _onAppStateChanged() {
    notifyListeners();
  }

  /// Strict guard: only authenticated Admin accounts can access Admin screens.
  bool get isAdminAuthorized {
    if (_overrideAdminAccess != null) return _overrideAdminAccess;
    return _appState.isLoggedIn && _appState.currentUser.isAdmin;
  }

  SkillHerUser get currentUser => _appState.currentUser;
  String get userSearchQuery => _userSearchQuery;
  AdminUserRoleFilter get roleFilter => _roleFilter;
  String? get lastCategoryBlockedMessage => _lastCategoryBlockedMessage;

  List<AdminCategoryItem> get categories => List.unmodifiable(_categories);

  /// Active working women earning or teaching on SkillHer (`provider` / `teacher`).
  List<SkillHerUser> get workingWomenUsers => managedUsers
      .where(
        (u) =>
            u.isActive &&
            u.gender == UserGender.female &&
            (u.roles.contains(SkillHerRole.provider) ||
                u.roles.contains(SkillHerRole.teacher)),
      )
      .toList();

  /// Registered users holding the Customer role.
  List<SkillHerUser> get registeredCustomers => managedUsers
      .where((u) => roleDisplayLabel(u) == 'Customer')
      .toList();

  int activeServiceCountForProvider(String providerId) => _appState.allServices
      .where(
        (s) =>
            s.providerId == providerId &&
            s.status == ListingStatus.active &&
            s.isActive,
      )
      .length;

  /// Enriched list of customers taking services (booking details + customer profile).
  List<CustomerBookingDetail> get customerBookings {
    return _appState.allRequests.map((req) {
      SkillHerUser? customer;
      for (final u in _appState.allUsers) {
        if (u.userId == req.customerId) {
          customer = u;
          break;
        }
      }
      return CustomerBookingDetail(
        request: req,
        customerCity: customer?.city ?? 'Bannu',
        customerGenderLabel: customer?.gender.label ?? 'Customer',
        customerEmail: customer?.email ?? 'customer@skillher.pk',
        customerPhone: customer?.phone,
      );
    }).toList();
  }

  AdminDashboardKpis get kpis {
    final users = managedUsers;
    final womenProviders =
        users.where((u) => roleDisplayLabel(u) == 'Woman Provider').length;
    final customers =
        users.where((u) => roleDisplayLabel(u) == 'Customer').length;
    final requests = _appState.allRequests;
    final pendingReqs =
        requests.where((r) => r.status == RequestStatus.pending).length;
    final openReqs = requests
        .where(
          (r) =>
              r.status == RequestStatus.pending ||
              r.status == RequestStatus.accepted ||
              r.status == RequestStatus.inProgress,
        )
        .length;
    final completedReqs =
        requests.where((r) => r.status == RequestStatus.completed).length;

    return AdminDashboardKpis(
      totalUsers: users.length,
      womenProviders: womenProviders,
      customers: customers,
      workingWomen: workingWomenUsers.length,
      totalServices: _appState.allServices.length,
      totalTutorials: _appState.allTutorials.length,
      pendingRequests: pendingReqs,
      completedOrders: completedReqs,
      pendingVerifications: users.where((u) => !u.isVerified).length,
      pendingListings: pendingListings.length,
      pendingTutorials: pendingTutorials.length,
      openRequests: openReqs,
      totalCustomerBookings: requests.length,
    );
  }

  /// All Customer and Woman Provider accounts visible in User Governance.
  List<SkillHerUser> get managedUsers {
    return _appState.allUsers.where((u) => !u.isAdmin).toList();
  }

  String roleDisplayLabel(SkillHerUser user) {
    if (user.isWomanProvider ||
        (user.gender == UserGender.female &&
            user.roles.contains(SkillHerRole.teacher))) {
      return 'Woman Provider';
    }
    if (user.roles.contains(SkillHerRole.customer)) {
      return 'Customer';
    }
    return user.gender == UserGender.female ? 'Woman Provider' : 'Customer';
  }

  List<SkillHerUser> get filteredUsers {
    final q = _userSearchQuery.trim().toLowerCase();
    return managedUsers.where((u) {
      final role = roleDisplayLabel(u);
      final matchesRole = switch (_roleFilter) {
        AdminUserRoleFilter.all => true,
        AdminUserRoleFilter.womanProvider => role == 'Woman Provider',
        AdminUserRoleFilter.workingWomen =>
          u.isActive &&
              u.gender == UserGender.female &&
              (u.roles.contains(SkillHerRole.provider) ||
                  u.roles.contains(SkillHerRole.teacher)),
        AdminUserRoleFilter.customer => role == 'Customer',
      };
      final matchesQuery = q.isEmpty ||
          u.fullName.toLowerCase().contains(q) ||
          u.city.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
      return matchesRole && matchesQuery;
    }).toList();
  }

  void setUserSearchQuery(String query) {
    _userSearchQuery = query;
    notifyListeners();
  }

  void setRoleFilter(AdminUserRoleFilter filter) {
    _roleFilter = filter;
    notifyListeners();
  }

  String verifyUser(SkillHerUser user) {
    if (user.isVerified) {
      return '${user.fullName} is already verified.';
    }
    _appState.toggleUserVerified(user.userId);
    return '${user.fullName} verified successfully.';
  }

  String suspendUser(SkillHerUser user) {
    if (!user.isActive) {
      return '${user.fullName} is already suspended.';
    }
    _appState.toggleUserActive(user.userId);
    return '${user.fullName} has been suspended.';
  }

  String activateUser(SkillHerUser user) {
    if (user.isActive) {
      return '${user.fullName} is already active.';
    }
    _appState.toggleUserActive(user.userId);
    return '${user.fullName} has been activated.';
  }

  String updateUserRoles(SkillHerUser user, List<SkillHerRole> roles) {
    if (roles.isEmpty) return 'Select at least one role.';
    _appState.updateUserRoles(user.userId, roles);
    return 'Roles updated for ${user.fullName}.';
  }

  void toggleCategoryEnabled(String categoryId, bool enabled) {
    final idx = _categories.indexWhere((c) => c.id == categoryId);
    if (idx == -1) return;
    final current = _categories[idx];
    if (current.isEnabled == enabled) return;

    _categories[idx] = current.copyWith(isEnabled: enabled);
    if (_appState.isCategoryEnabled(current.stateCategoryId) != enabled) {
      _appState.toggleCategoryEnabled(current.stateCategoryId);
    }
    notifyListeners();
  }

  /// Strictly enforces Cooking & Baking exclusion when someone attempts to add a category.
  ({bool ok, String message}) attemptAddCategory(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) {
      const msg = 'Please enter a category name.';
      _lastCategoryBlockedMessage = msg;
      notifyListeners();
      return (ok: false, message: msg);
    }
    if (AdminCategoryRules.isBlockedName(trimmed)) {
      final msg =
          'Blocked: "$trimmed" is excluded. Cooking and Baking cannot be added to SkillHer.';
      _lastCategoryBlockedMessage = msg;
      notifyListeners();
      return (ok: false, message: msg);
    }
    final msg =
        'Blocked: Only the 7 approved SkillHer categories are allowed.';
    _lastCategoryBlockedMessage = msg;
    notifyListeners();
    return (ok: false, message: msg);
  }

  void clearBlockedCategoryMessage() {
    _lastCategoryBlockedMessage = null;
    notifyListeners();
  }

  /// Pending service listings waiting for Admin review (`ListingStatus.pendingReview`).
  List<ServiceListing> get pendingListings => _appState.pendingServices;

  /// Pending tutorials waiting for Admin review (`UC-05`, `UC-10`, `WF-14`).
  List<TutorialItem> get pendingTutorials => _appState.pendingTutorials;

  /// Approved listings currently visible to Customers (`appState.activeServices`).
  List<ServiceListing> get approvedCustomerServices => _appState.activeServices;

  /// Approved tutorials currently visible in Learn (`appState.activeTutorials`).
  List<TutorialItem> get approvedTutorials => _appState.activeTutorials;

  /// Rejected listings currently hidden from Customers.
  List<ServiceListing> get rejectedListings => _appState.allServices
      .where((s) => s.status == ListingStatus.rejected)
      .toList();

  /// Open requests overview (Pending / Accepted / In Progress).
  List<ServiceRequest> get openRequests => _appState.allRequests
      .where(
        (r) =>
            r.status == RequestStatus.pending ||
            r.status == RequestStatus.accepted ||
            r.status == RequestStatus.inProgress,
      )
      .toList();

  String approveListing(ServiceListing listing) {
    _appState.moderateService(listing.serviceId, true);
    return '"${listing.title}" approved and is now visible to customers.';
  }

  String rejectListing(ServiceListing listing) {
    _appState.moderateService(listing.serviceId, false);
    return '"${listing.title}" rejected and hidden from customers.';
  }

  String approveTutorial(TutorialItem tutorial) {
    _appState.moderateTutorial(tutorial.tutorialId, true);
    return 'Tutorial "${tutorial.title}" approved and published to Learn.';
  }

  String rejectTutorial(TutorialItem tutorial) {
    _appState.moderateTutorial(tutorial.tutorialId, false);
    return 'Tutorial "${tutorial.title}" rejected and hidden.';
  }

  String updateRequestStatus(String requestId, RequestStatus status) {
    _appState.overrideRequestStatusByAdmin(requestId, status);
    return 'Request updated to ${status.label}.';
  }

  ({bool ok, String message}) sendBroadcast({
    required String title,
    required String body,
  }) {
    if (title.trim().isEmpty || body.trim().isEmpty) {
      return (ok: false, message: 'Enter both announcement title and message.');
    }
    _appState.sendAdminBroadcast(title: title, body: body);
    return (
      ok: true,
      message: 'Platform notification sent to all SkillHer users.',
    );
  }

  void signOutAdmin() {
    _appState.signOut();
  }

  @override
  void dispose() {
    _appState.removeListener(_onAppStateChanged);
    super.dispose();
  }
}

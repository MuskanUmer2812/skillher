import 'package:flutter/material.dart';

import '../../features/home/models/home_models.dart';
import '../models/skillher_models.dart';

/// Central application store implementing the SkillHer SRS workflows:
/// - Auth & Dual-Role routing (`UC-01`, Flowchart Page 3)
/// - 7 Allowed Categories + Strict Cooking Exclusion (`UC-05`, `UC-06`, `UC-10`)
/// - Services, Tutorials, Bookmarks, Portfolio, Requests (Flowchart 1B)
/// - Real-Time Chat (`UC-09`), Notifications (`WF-12`), Moderation (`Flowchart 1C`)
class SkillHerAppState extends ChangeNotifier {
  SkillHerAppState() {
    _seedInitialData();
  }

  // ── Core Collections (Mirroring Cloud Firestore Root Collections) ──────────
  final List<SkillHerUser> _users = <SkillHerUser>[];
  final List<SkillCategory> _categories = <SkillCategory>[];
  final Map<String, bool> _categoryActiveMap = <String, bool>{};
  final List<PortfolioItem> _portfolioItems = <PortfolioItem>[];
  final List<ServiceListing> _services = <ServiceListing>[];
  final List<TutorialItem> _tutorials = <TutorialItem>[];
  final List<ServiceRequest> _requests = <ServiceRequest>[];
  final List<ChatConversation> _conversations = <ChatConversation>[];
  final List<AppNotification> _notifications = <AppNotification>[];

  final Set<String> _bookmarkedTutorialIds = <String>{'tut_305'};
  final Set<String> _savedTeacherIds = <String>{'u_sara04'};

  SkillHerUser? _currentUser;
  SkillHerRole _activeRole = SkillHerRole.provider;
  bool _isUrdu = false;
  int _idCounter = 100;

  // ── Public Getters ────────────────────────────────────────────────────────
  SkillHerUser get currentUser => _currentUser ?? _users.first;
  bool get isLoggedIn => _currentUser != null;
  SkillHerRole get activeRole => _activeRole;
  bool get isUrdu => _isUrdu;

  List<SkillHerUser> get allUsers => List<SkillHerUser>.unmodifiable(_users);
  List<SkillCategory> get categories =>
      List<SkillCategory>.unmodifiable(_categories);

  /// Only active, non-Cooking categories visible to learners & customers.
  List<SkillCategory> get activeCategories => _categories
      .where(
        (cat) =>
            (_categoryActiveMap[cat.id] ?? true) &&
            SkillHerHomeData.isCategoryAllowed(cat.id),
      )
      .toList();

  bool isCategoryEnabled(String categoryId) =>
      _categoryActiveMap[categoryId] ?? true;

  List<ServiceListing> get activeServices => _services
      .where(
        (s) =>
            s.status == ListingStatus.active &&
            s.isActive &&
            SkillHerHomeData.isCategoryAllowed(s.categoryId) &&
            isCategoryEnabled(s.categoryId),
      )
      .toList();

  List<ServiceListing> get pendingServices =>
      _services.where((s) => s.status == ListingStatus.pendingReview).toList();

  List<ServiceListing> get allServices =>
      List<ServiceListing>.unmodifiable(_services);

  List<TutorialItem> get activeTutorials => _tutorials
      .where(
        (t) =>
            t.status == ListingStatus.active &&
            SkillHerHomeData.isCategoryAllowed(t.categoryId) &&
            isCategoryEnabled(t.categoryId),
      )
      .toList();

  List<TutorialItem> get pendingTutorials =>
      _tutorials.where((t) => t.status == ListingStatus.pendingReview).toList();

  List<TutorialItem> get allTutorials =>
      List<TutorialItem>.unmodifiable(_tutorials);

  List<SkillHerUser> get teachers => _users
      .where((u) => u.isActive && u.roles.contains(SkillHerRole.teacher))
      .toList();

  List<SkillHerUser> get verifiedProviders => _users
      .where((u) => u.isActive && u.isVerified && u.isWomanProvider)
      .toList();

  List<PortfolioItem> portfolioForUser(String userId) =>
      _portfolioItems.where((item) => item.userId == userId).toList();

  List<ServiceListing> servicesForProvider(String providerId) =>
      _services.where((s) => s.providerId == providerId).toList();

  List<TutorialItem> tutorialsForTeacher(String teacherId) =>
      _tutorials.where((t) => t.teacherId == teacherId).toList();

  List<ServiceRequest> get receivedRequests =>
      _requests.where((r) => r.providerId == currentUser.userId).toList();

  List<ServiceRequest> get sentRequests =>
      _requests.where((r) => r.customerId == currentUser.userId).toList();

  List<ServiceRequest> get allRequests =>
      List<ServiceRequest>.unmodifiable(_requests);

  int get openRequestsCount => _requests
      .where(
        (r) =>
            r.status == RequestStatus.pending ||
            r.status == RequestStatus.accepted ||
            r.status == RequestStatus.inProgress,
      )
      .length;

  List<ChatConversation> get conversations =>
      List<ChatConversation>.unmodifiable(_conversations);

  List<AppNotification> get notifications =>
      List<AppNotification>.unmodifiable(_notifications);

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  bool isTutorialBookmarked(String tutorialId) =>
      _bookmarkedTutorialIds.contains(tutorialId);

  bool isTeacherSaved(String teacherId) =>
      _savedTeacherIds.contains(teacherId);

  // ── Authentication & Role Routing (UC-01) ─────────────────────────────────

  /// Signs in a user by email; enforces `isActive` guard and routes by role.
  /// Returns `null` on success, or an error string if the account is suspended.
  String? signInWithEmail(String email) {
    final normalized = email.trim().toLowerCase();
    final existingIndex = _users.indexWhere(
      (u) => u.email.toLowerCase() == normalized,
    );

    if (existingIndex != -1) {
      final matched = _users[existingIndex];
      if (!matched.isActive) {
        return 'Account suspended by Admin. Contact SkillHer support.';
      }
      _currentUser = matched.copyWith(fcmToken: 'fcm_live_${matched.userId}');
      _activeRole = matched.roles.contains(SkillHerRole.admin)
          ? SkillHerRole.admin
          : matched.roles.first;
      notifyListeners();
      return null;
    }

    // Creates a clean session profile for custom demo emails typed in LoginPage.
    final prefix = normalized.split('@').first;
    final cleanName = prefix.isEmpty
        ? 'Ayesha'
        : prefix
            .split(RegExp(r'[._\-]'))
            .where((s) => s.isNotEmpty)
            .map((s) => s[0].toUpperCase() + s.substring(1))
            .join(' ');

    final isAdminDemo = normalized.startsWith('admin');
    final newUser = SkillHerUser(
      userId: 'u_demo_${++_idCounter}',
      fullName: cleanName.isEmpty ? 'Ayesha' : cleanName,
      email: normalized,
      gender: UserGender.female,
      roles: isAdminDemo
          ? const <SkillHerRole>[SkillHerRole.admin]
          : const <SkillHerRole>[SkillHerRole.provider, SkillHerRole.learner],
      skills: const <String>['stitching', 'graphic-design'],
      bio: 'Learning practical digital & creative skills on SkillHer.',
      city: 'Bannu',
      isVerified: true,
      isActive: true,
      ratingAvg: 4.8,
      ratingCount: 12,
      fcmToken: 'fcm_demo_$_idCounter',
    );
    _users.add(newUser);
    _currentUser = newUser;
    _activeRole = newUser.roles.first;
    notifyListeners();
    return null;
  }

  /// Registers a new user from WF-03 enforcing Male/Female role rules (Page 6).
  String? registerAccount({
    required String fullName,
    required String email,
    String? phone,
    required UserGender gender,
    required List<SkillHerRole> selectedRoles,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (_users.any((u) => u.email.toLowerCase() == normalizedEmail)) {
      return 'An account with this email already exists. Please sign in.';
    }

    // Enforce SRS scope rule: Male accounts default to Customer / Learner.
    final sanitizedRoles = gender == UserGender.male
        ? selectedRoles
            .where(
              (r) => r == SkillHerRole.customer || r == SkillHerRole.learner,
            )
            .toList()
        : selectedRoles.toList();

    if (sanitizedRoles.isEmpty) {
      sanitizedRoles.add(
        gender == UserGender.male
            ? SkillHerRole.customer
            : SkillHerRole.learner,
      );
    }

    final newUser = SkillHerUser(
      userId: 'u_reg_${++_idCounter}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone?.trim().isEmpty ?? true ? null : phone!.trim(),
      gender: gender,
      roles: sanitizedRoles,
      skills: const <String>['stitching'],
      bio: 'SkillHer member from Bannu.',
      city: 'Bannu',
      isVerified: false,
      isActive: true,
      ratingAvg: 5.0,
      ratingCount: 0,
      fcmToken: 'fcm_reg_$_idCounter',
    );
    _users.add(newUser);
    _currentUser = newUser;
    _activeRole = sanitizedRoles.first;
    notifyListeners();
    return null;
  }

  void signOut() {
    _currentUser = null;
    notifyListeners();
  }

  void switchActiveRole(SkillHerRole role) {
    _activeRole = role;
    notifyListeners();
  }

  void setLanguage(bool useUrdu) {
    _isUrdu = useUrdu;
    notifyListeners();
  }

  // ── Profile & Portfolio (UC-02 / WF-09) ──────────────────────────────────

  void updateProfile({
    required String fullName,
    required String city,
    required String bio,
  }) {
    final updated = currentUser.copyWith(
      fullName: fullName.trim(),
      city: city.trim(),
      bio: bio.trim(),
    );
    _replaceUser(updated);
    _currentUser = updated;
    notifyListeners();
  }

  String? addPortfolioItem({
    required String title,
    required String description,
    required String categoryId,
    required String mediaType,
  }) {
    if (!SkillHerHomeData.isCategoryAllowed(title) ||
        !SkillHerHomeData.isCategoryAllowed(categoryId)) {
      return 'Cooking items are excluded from SkillHer by platform policy.';
    }
    final category = _categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => _categories.first,
    );
    _portfolioItems.insert(
      0,
      PortfolioItem(
        portfolioId: 'pf_${++_idCounter}',
        userId: currentUser.userId,
        categoryId: category.id,
        categoryLabel: category.label,
        title: title.trim(),
        description: description.trim(),
        mediaType: mediaType,
        tagLabel: category.label,
      ),
    );
    notifyListeners();
    return null;
  }

  // ── Bookmarks & Saved Tutors (UC-03 / UC-04 / WF-05 / WF-06) ─────────────

  void toggleTutorialBookmark(String tutorialId) {
    if (_bookmarkedTutorialIds.contains(tutorialId)) {
      _bookmarkedTutorialIds.remove(tutorialId);
    } else {
      _bookmarkedTutorialIds.add(tutorialId);
    }
    notifyListeners();
  }

  void toggleSaveTeacher(String teacherId) {
    if (_savedTeacherIds.contains(teacherId)) {
      _savedTeacherIds.remove(teacherId);
    } else {
      _savedTeacherIds.add(teacherId);
    }
    notifyListeners();
  }

  // ── Create Listing / Tutorial + Cooking Guard (Flowchart 1C / WF-13) ─────

  String? submitNewService({
    required String title,
    required String categoryId,
    required int priceMinPkr,
    required String deliveryMode,
    required String description,
  }) {
    if (!SkillHerHomeData.isCategoryAllowed(title) ||
        !SkillHerHomeData.isCategoryAllowed(categoryId)) {
      return 'Blocked: Cooking, recipe, and baking categories are excluded.';
    }
    if (currentUser.gender != UserGender.female && !currentUser.isAdmin) {
      return 'Only woman Service Providers can publish service listings.';
    }
    final cat = _categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => _categories.first,
    );

    final listing = ServiceListing(
      serviceId: 'svc_${++_idCounter}',
      providerId: currentUser.userId,
      providerName: currentUser.fullName,
      categoryId: cat.id,
      categoryLabel: cat.label,
      title: title.trim(),
      description: description.trim(),
      priceMinPkr: priceMinPkr,
      priceMaxPkr: priceMinPkr + 1500,
      pricingUnit: 'per job',
      deliveryMode: deliveryMode,
      ratingAvg: 5.0,
      orderCount: 0,
      status: ListingStatus.pendingReview,
      isActive: true,
      previewTag: cat.label,
      icon: cat.icon,
      isProviderVerified: currentUser.isVerified,
    );
    _services.insert(0, listing);
    _addNotification(
      recipientId: 'u_admin01',
      type: 'admin',
      title: 'Service Awaiting Review',
      body: '${currentUser.firstName} submitted "${listing.title}".',
      refType: 'service',
      refId: listing.serviceId,
    );
    notifyListeners();
    return null;
  }

  String? submitNewTutorial({
    required String title,
    required String categoryId,
    required String durationLabel,
    required String resourceType,
    required String level,
    required String description,
  }) {
    if (!SkillHerHomeData.isCategoryAllowed(title) ||
        !SkillHerHomeData.isCategoryAllowed(categoryId)) {
      return 'Blocked: Cooking, recipe, and baking tutorials are excluded.';
    }
    final cat = _categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => _categories.first,
    );

    final tutorial = TutorialItem(
      tutorialId: 'tut_${++_idCounter}',
      teacherId: currentUser.userId,
      teacherName: currentUser.fullName,
      categoryId: cat.id,
      categoryLabel: cat.label,
      title: title.trim(),
      description: description.trim(),
      level: level,
      resourceType: resourceType,
      durationLabel: durationLabel.trim(),
      tags: <String>[cat.id, level.toLowerCase()],
      status: ListingStatus.pendingReview,
      viewsCount: 0,
    );
    _tutorials.insert(0, tutorial);
    _addNotification(
      recipientId: 'u_admin01',
      type: 'admin',
      title: 'Tutorial Awaiting Review',
      body: '${currentUser.firstName} submitted "${tutorial.title}".',
      refType: 'tutorial',
      refId: tutorial.tutorialId,
    );
    notifyListeners();
    return null;
  }

  // ── Service Requests Lifecycle (Flowchart 1B / WF-08 / WF-10) ────────────

  void submitServiceRequest({
    required ServiceListing service,
    required String preferredDate,
    required String requestNote,
    String? deliveryMode,
  }) {
    final request = ServiceRequest(
      requestId: 'req_${++_idCounter}',
      serviceId: service.serviceId,
      serviceTitle: service.title,
      customerId: currentUser.userId,
      customerName: currentUser.fullName,
      providerId: service.providerId,
      providerName: service.providerName,
      categoryId: service.categoryId,
      requestNote: requestNote.trim(),
      preferredDate: preferredDate.trim(),
      deliveryMode: deliveryMode ?? service.deliveryMode,
      status: RequestStatus.pending,
      quotedPricePkr: service.priceMinPkr,
    );
    _requests.insert(0, request);
    _addNotification(
      recipientId: service.providerId,
      type: 'request',
      title: 'New Service Request',
      body: '${currentUser.firstName} requested ${service.title}.',
      refType: 'service_request',
      refId: request.requestId,
    );
    notifyListeners();
  }

  void updateRequestStatus(
    String requestId,
    RequestStatus nextStatus, {
    int? quotedPricePkr,
    String? reason,
  }) {
    final index = _requests.indexWhere((r) => r.requestId == requestId);
    if (index == -1) return;
    final current = _requests[index];
    if (!current.status.canTransitionTo(nextStatus)) return;

    final updated = current.copyWith(
      status: nextStatus,
      quotedPricePkr: quotedPricePkr ?? current.quotedPricePkr,
      reason: reason,
    );
    _requests[index] = updated;

    if (nextStatus == RequestStatus.accepted) {
      openOrCreateConversation(
        peerId: updated.customerId == currentUser.userId
            ? updated.providerId
            : updated.customerId,
        peerName: updated.customerId == currentUser.userId
            ? updated.providerName
            : updated.customerName,
        contextType: 'request',
        contextId: updated.requestId,
        contextTitle: 'Re: ${updated.serviceTitle}',
        contextStatus: 'Accepted',
      );
    }

    _addNotification(
      recipientId: updated.customerId,
      type: 'request',
      title: 'Request ${nextStatus.label}',
      body: '${updated.serviceTitle} is now ${nextStatus.label.toLowerCase()}.',
      refType: 'service_request',
      refId: updated.requestId,
    );
    notifyListeners();
  }

  /// Phase 2 Optional Review & Payment Ref (`UC-12`).
  void submitRequestReviewAndPayment({
    required String requestId,
    required int rating,
    required String comment,
    String? paymentNote,
  }) {
    final index = _requests.indexWhere((r) => r.requestId == requestId);
    if (index == -1) return;
    _requests[index] = _requests[index].copyWith(
      rating: rating,
      reviewComment: comment.trim(),
      paymentNote: paymentNote?.trim().isEmpty ?? true
          ? _requests[index].paymentNote
          : paymentNote!.trim(),
    );
    notifyListeners();
  }

  // ── Real-Time Chat (UC-09 / WF-11) ────────────────────────────────────────

  ChatConversation openOrCreateConversation({
    required String peerId,
    required String peerName,
    String contextType = 'general',
    String contextId = '',
    required String contextTitle,
    String contextStatus = 'Active',
  }) {
    final existingIdx = _conversations.indexWhere(
      (c) => c.peerId == peerId && c.contextTitle == contextTitle,
    );
    if (existingIdx != -1) {
      final cleared = _conversations[existingIdx].copyWith(unreadCount: 0);
      _conversations[existingIdx] = cleared;
      notifyListeners();
      return cleared;
    }

    final thread = ChatConversation(
      conversationId: 'conv_${++_idCounter}',
      participantIds: <String>[currentUser.userId, peerId],
      peerId: peerId,
      peerName: peerName,
      isPeerOnline: true,
      contextType: contextType,
      contextId: contextId,
      contextTitle: contextTitle,
      contextStatus: contextStatus,
      lastMessage: 'Assalam-o-Alaikum! Conversation started.',
      lastAtLabel: 'Just now',
      unreadCount: 0,
      messages: <ChatMessage>[
        ChatMessage(
          messageId: 'msg_${++_idCounter}',
          senderId: currentUser.userId,
          text: 'Assalam-o-Alaikum! Let us discuss $contextTitle.',
          sentAtLabel: 'Just now',
          isRead: true,
        ),
      ],
    );
    _conversations.insert(0, thread);
    notifyListeners();
    return thread;
  }

  void markConversationRead(String conversationId) {
    final idx =
        _conversations.indexWhere((c) => c.conversationId == conversationId);
    if (idx == -1) return;
    _conversations[idx] = _conversations[idx].copyWith(unreadCount: 0);
    notifyListeners();
  }

  void sendChatMessage({
    required String conversationId,
    required String text,
    String? attachmentLabel,
  }) {
    final idx =
        _conversations.indexWhere((c) => c.conversationId == conversationId);
    if (idx == -1) return;

    final trimmed = text.trim();
    if (trimmed.isEmpty && attachmentLabel == null) return;

    final message = ChatMessage(
      messageId: 'msg_${++_idCounter}',
      senderId: currentUser.userId,
      text: trimmed.isEmpty ? 'Shared an attachment' : trimmed,
      sentAtLabel: 'Now',
      attachmentLabel: attachmentLabel,
      isRead: true,
    );
    final current = _conversations[idx];
    final updatedMessages = List<ChatMessage>.from(current.messages)
      ..add(message);
    _conversations[idx] = current.copyWith(
      lastMessage: attachmentLabel != null
          ? '[Attachment] ${message.text}'
          : message.text,
      lastAtLabel: 'Now',
      unreadCount: 0,
      messages: updatedMessages,
    );
    notifyListeners();
  }

  // ── Notifications (WF-12) ─────────────────────────────────────────────────

  void markNotificationRead(String notificationId) {
    final idx =
        _notifications.indexWhere((n) => n.notificationId == notificationId);
    if (idx == -1) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  // ── Admin Moderation & Governance (UC-10 / WF-14 / WF-15) ────────────────

  void moderateService(String serviceId, bool approve) {
    final idx = _services.indexWhere((s) => s.serviceId == serviceId);
    if (idx == -1) return;
    final item = _services[idx];
    _services[idx] = item.copyWith(
      status: approve ? ListingStatus.active : ListingStatus.rejected,
    );
    _addNotification(
      recipientId: item.providerId,
      type: 'admin',
      title: approve ? 'Listing Approved by Admin' : 'Listing Rejected',
      body: approve
          ? '"${item.title}" is now live in Services Marketplace.'
          : '"${item.title}" needs edits before publishing.',
      refType: 'service',
      refId: item.serviceId,
    );
    notifyListeners();
  }

  void moderateTutorial(String tutorialId, bool approve) {
    final idx = _tutorials.indexWhere((t) => t.tutorialId == tutorialId);
    if (idx == -1) return;
    final item = _tutorials[idx];
    _tutorials[idx] = item.copyWith(
      status: approve ? ListingStatus.active : ListingStatus.rejected,
    );
    _addNotification(
      recipientId: item.teacherId,
      type: 'admin',
      title: approve ? 'Tutorial Published' : 'Tutorial Needs Revision',
      body: approve
          ? '"${item.title}" is now live in Learn Skills.'
          : '"${item.title}" was declined by Admin.',
      refType: 'tutorial',
      refId: item.tutorialId,
    );
    notifyListeners();
  }

  void toggleUserVerified(String userId) {
    final idx = _users.indexWhere((u) => u.userId == userId);
    if (idx == -1) return;
    _users[idx] = _users[idx].copyWith(isVerified: !_users[idx].isVerified);
    notifyListeners();
  }

  void toggleUserActive(String userId) {
    final idx = _users.indexWhere((u) => u.userId == userId);
    if (idx == -1) return;
    _users[idx] = _users[idx].copyWith(isActive: !_users[idx].isActive);
    notifyListeners();
  }

  /// Updates assigned roles for a user from Super Admin User Governance.
  void updateUserRoles(String userId, List<SkillHerRole> roles) {
    final idx = _users.indexWhere((u) => u.userId == userId);
    if (idx == -1 || roles.isEmpty) return;
    final user = _users[idx];
    final sanitized = user.gender == UserGender.male
        ? roles
            .where(
              (r) =>
                  r == SkillHerRole.customer ||
                  r == SkillHerRole.learner ||
                  r == SkillHerRole.admin,
            )
            .toList()
        : roles;
    if (sanitized.isEmpty) return;
    _users[idx] = user.copyWith(roles: sanitized);
    notifyListeners();
  }

  /// Pauses or resumes an active service listing from Super Admin Content tab.
  void toggleServicePause(String serviceId) {
    final idx = _services.indexWhere((s) => s.serviceId == serviceId);
    if (idx == -1) return;
    final item = _services[idx];
    _services[idx] = item.copyWith(isActive: !item.isActive);
    notifyListeners();
  }

  /// Creates a new Team Admin, Freelancer, or Client account directly from Admin Console.
  String? createUserByAdmin({
    required String fullName,
    required String email,
    required UserGender gender,
    required List<SkillHerRole> roles,
    String city = 'Bannu',
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = fullName.trim();
    if (trimmedName.length < 2) return 'Enter a valid full name.';
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return 'Enter a valid email address.';
    }
    if (_users.any((u) => u.email.toLowerCase() == normalizedEmail)) {
      return 'An account with this email already exists.';
    }

    final sanitizedRoles = gender == UserGender.male
        ? roles
            .where(
              (r) =>
                  r == SkillHerRole.customer ||
                  r == SkillHerRole.learner ||
                  r == SkillHerRole.admin,
            )
            .toList()
        : roles.toList();

    if (sanitizedRoles.isEmpty) {
      sanitizedRoles.add(
        gender == UserGender.male
            ? SkillHerRole.customer
            : SkillHerRole.learner,
      );
    }

    final created = SkillHerUser(
      userId: 'u_adm_${++_idCounter}',
      fullName: trimmedName,
      email: normalizedEmail,
      gender: gender,
      roles: sanitizedRoles,
      skills: sanitizedRoles.contains(SkillHerRole.admin)
          ? const <String>[]
          : const <String>['stitching'],
      bio: sanitizedRoles.contains(SkillHerRole.admin)
          ? 'SkillHer Team Admin with full platform governance.'
          : 'Managed SkillHer member.',
      city: city.trim().isEmpty ? 'Bannu' : city.trim(),
      isVerified: true,
      isActive: true,
      ratingAvg: 5.0,
      ratingCount: 0,
    );
    _users.insert(0, created);
    notifyListeners();
    return null;
  }

  /// Removes a non-current user account from Super Admin User Management.
  void deleteUser(String userId) {
    if (userId == currentUser.userId) return;
    _users.removeWhere((u) => u.userId == userId);
    notifyListeners();
  }

  /// Removes a service listing completely from Super Admin Content oversight.
  void deleteService(String serviceId) {
    _services.removeWhere((s) => s.serviceId == serviceId);
    notifyListeners();
  }

  /// Removes a tutorial completely from Super Admin Content oversight.
  void deleteTutorial(String tutorialId) {
    _tutorials.removeWhere((t) => t.tutorialId == tutorialId);
    notifyListeners();
  }

  /// Allows Super Admin Team to accept, complete, cancel, or reject any booking.
  void overrideRequestStatusByAdmin(String requestId, RequestStatus status) {
    final index = _requests.indexWhere((r) => r.requestId == requestId);
    if (index == -1) return;
    final current = _requests[index];
    if (!current.status.canTransitionTo(status)) return;
    _requests[index] = current.copyWith(status: status);
    _addNotification(
      recipientId: current.customerId,
      type: 'admin',
      title: 'Request Updated by Admin',
      body: '${current.serviceTitle} updated to ${status.label}.',
      refType: 'service_request',
      refId: current.requestId,
    );
    notifyListeners();
  }

  /// Sends a platform-wide announcement visible in Notifications Center.
  void sendAdminBroadcast({
    required String title,
    required String body,
  }) {
    if (title.trim().isEmpty || body.trim().isEmpty) return;
    _addNotification(
      recipientId: 'all',
      type: 'admin',
      title: title.trim(),
      body: body.trim(),
      refType: 'admin_broadcast',
      refId: 'broadcast',
    );
    notifyListeners();
  }

  int get verifiedUsersCount => _users.where((u) => u.isVerified).length;
  int get completedRequestsCount =>
      _requests.where((r) => r.status == RequestStatus.completed).length;

  void toggleCategoryEnabled(String categoryId) {
    _categoryActiveMap[categoryId] = !(_categoryActiveMap[categoryId] ?? true);
    notifyListeners();
  }

  /// Enforces the strict SRS rule blocking Cooking/Recipe/Baking categories.
  String? tryAddCategory(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Enter a category name.';
    if (!SkillHerHomeData.isCategoryAllowed(trimmed)) {
      return 'Security Rule Active: "Cooking", "Baking", and "Recipe" categories are strictly prohibited.';
    }
    return 'Platform scope locks categories to the 7 approved skills.';
  }

  // ── Internal Helpers & Seed Data (Page 10 JSON Samples) ───────────────────

  void _replaceUser(SkillHerUser updated) {
    final idx = _users.indexWhere((u) => u.userId == updated.userId);
    if (idx != -1) {
      _users[idx] = updated;
    }
  }

  void _addNotification({
    required String recipientId,
    required String type,
    required String title,
    required String body,
    required String refType,
    required String refId,
  }) {
    _notifications.insert(
      0,
      AppNotification(
        notificationId: 'notif_${++_idCounter}',
        recipientId: recipientId,
        type: type,
        title: title,
        body: body,
        refType: refType,
        refId: refId,
        isRead: false,
        isToday: true,
        timeLabel: 'Just now',
      ),
    );
  }

  void _seedInitialData() {
    _categories.addAll(SkillHerHomeData.allowedCategories);
    for (final cat in _categories) {
      _categoryActiveMap[cat.id] = true;
    }

    _users.addAll(const <SkillHerUser>[
      SkillHerUser(
        userId: 'u_ayesha01',
        fullName: 'Ayesha Younas',
        email: 'ayesha@skillher.pk',
        phone: '+92 300 1234567',
        gender: UserGender.female,
        roles: <SkillHerRole>[SkillHerRole.provider, SkillHerRole.learner],
        skills: <String>['stitching', 'embroidery', 'graphic-design'],
        bio: 'Neat finishing for party wear, shalwar kameez & bridal dresses.',
        city: 'Bannu',
        isVerified: true,
        isActive: true,
        ratingAvg: 4.8,
        ratingCount: 32,
      ),
      SkillHerUser(
        userId: 'u_sara04',
        fullName: 'Sara Khan',
        email: 'sara@skillher.pk',
        phone: '+92 312 7654321',
        gender: UserGender.female,
        roles: <SkillHerRole>[SkillHerRole.teacher, SkillHerRole.provider],
        skills: <String>['graphic-design', 'freelancing', 'branding'],
        bio: '5+ years teaching Canva, Adobe Illustrator & Fiverr profile setup for beginners. Online & Q&A chat support available.',
        city: 'Bannu',
        isVerified: true,
        isActive: true,
        ratingAvg: 4.9,
        ratingCount: 44,
        learnersCount: 240,
      ),
      SkillHerUser(
        userId: 'u_muskan02',
        fullName: 'Muskan Umar',
        email: 'muskan@skillher.pk',
        gender: UserGender.female,
        roles: <SkillHerRole>[SkillHerRole.provider, SkillHerRole.teacher],
        skills: <String>['digital-marketing'],
        bio: 'Social media growth strategist helping women-led businesses.',
        city: 'Bannu',
        isVerified: true,
        isActive: true,
        ratingAvg: 4.9,
        ratingCount: 19,
        learnersCount: 115,
      ),
      SkillHerUser(
        userId: 'u_kiran03',
        fullName: 'Kiran Shehbaz',
        email: 'kiran@skillher.pk',
        gender: UserGender.female,
        roles: <SkillHerRole>[SkillHerRole.provider, SkillHerRole.teacher],
        skills: <String>['content-writing'],
        bio: 'SEO blog writer & Fiverr content mentor.',
        city: 'Bannu',
        isVerified: true,
        isActive: true,
        ratingAvg: 4.7,
        ratingCount: 21,
        learnersCount: 95,
      ),
      SkillHerUser(
        userId: 'u_wajiha05',
        fullName: 'Wajiha Younas',
        email: 'wajiha@skillher.pk',
        gender: UserGender.female,
        roles: <SkillHerRole>[SkillHerRole.teacher, SkillHerRole.provider],
        skills: <String>['web-development'],
        bio: 'Flutter & Web UI developer mentoring women in tech.',
        city: 'Bannu',
        isVerified: true,
        isActive: true,
        ratingAvg: 4.9,
        ratingCount: 28,
        learnersCount: 180,
      ),
      SkillHerUser(
        userId: 'u_usman09',
        fullName: 'Usman Ali',
        email: 'usman@skillher.pk',
        gender: UserGender.male,
        roles: <SkillHerRole>[SkillHerRole.customer],
        skills: <String>[],
        bio: 'Customer booking verified local & remote services.',
        city: 'Bannu',
        isVerified: false,
        isActive: true,
        ratingAvg: 5.0,
        ratingCount: 4,
      ),
      SkillHerUser(
        userId: 'u_admin01',
        fullName: 'Taimoor Khan (Admin)',
        email: 'admin@skillher.pk',
        gender: UserGender.male,
        roles: <SkillHerRole>[SkillHerRole.admin],
        skills: <String>[],
        bio: 'SkillHer platform moderation & governance.',
        city: 'Bannu',
        isVerified: true,
        isActive: true,
        ratingAvg: 5.0,
        ratingCount: 0,
      ),
    ]);

    _currentUser = _users.first;
    _activeRole = SkillHerRole.provider;

    _portfolioItems.addAll(const <PortfolioItem>[
      PortfolioItem(
        portfolioId: 'pf_1',
        userId: 'u_ayesha01',
        categoryId: 'stitching',
        categoryLabel: 'Stitching',
        title: 'Bridal Lehnga Stitching',
        description: 'Hand-finished silk lining and custom borders.',
        mediaType: 'image',
        tagLabel: 'Stitching',
      ),
      PortfolioItem(
        portfolioId: 'pf_2',
        userId: 'u_ayesha01',
        categoryId: 'stitching',
        categoryLabel: 'Embroidery',
        title: 'Floral Neckline Embroidery',
        description: 'Fine threadwork on cotton lawn suits.',
        mediaType: 'image',
        tagLabel: 'Embroidery',
      ),
      PortfolioItem(
        portfolioId: 'pf_3',
        userId: 'u_ayesha01',
        categoryId: 'graphic-design',
        categoryLabel: 'Design',
        title: 'Boutique Brand Tag',
        description: 'Minimal pastel packaging card design.',
        mediaType: 'image',
        tagLabel: 'Design',
      ),
    ]);

    _services.addAll(const <ServiceListing>[
      ServiceListing(
        serviceId: 'svc_1042',
        providerId: 'u_ayesha01',
        providerName: 'Ayesha Younas',
        categoryId: 'stitching',
        categoryLabel: 'Stitching',
        title: 'Custom Stitching',
        description:
            'Neat finishing for party wear, shalwar kameez & bridal dresses. Turnaround 3–5 days.',
        priceMinPkr: 1800,
        priceMaxPkr: 4500,
        pricingUnit: 'per suit',
        deliveryMode: 'Home / Local',
        ratingAvg: 4.8,
        orderCount: 32,
        status: ListingStatus.active,
        isActive: true,
        previewTag: 'Bridal Suit',
        icon: Icons.checkroom_outlined,
      ),
      ServiceListing(
        serviceId: 'svc_1043',
        providerId: 'u_sara04',
        providerName: 'Sara Khan',
        categoryId: 'graphic-design',
        categoryLabel: 'Graphic Design',
        title: 'Logo & Brand Kit',
        description:
            'Complete Canva & Illustrator brand logo, color palette, and social templates.',
        priceMinPkr: 3500,
        priceMaxPkr: 7000,
        pricingUnit: 'per kit',
        deliveryMode: 'Remote',
        ratingAvg: 4.9,
        orderCount: 41,
        status: ListingStatus.active,
        isActive: true,
        previewTag: 'Logo Sample',
        icon: Icons.brush_outlined,
      ),
      ServiceListing(
        serviceId: 'svc_1044',
        providerId: 'u_muskan02',
        providerName: 'Muskan Umar',
        categoryId: 'digital-marketing',
        categoryLabel: 'Marketing',
        title: 'Social Media Management',
        description:
            'Monthly Instagram & Facebook content calendar, reels captions & growth audit.',
        priceMinPkr: 8000,
        priceMaxPkr: 15000,
        pricingUnit: 'mo',
        deliveryMode: 'Remote',
        ratingAvg: 4.9,
        orderCount: 19,
        status: ListingStatus.active,
        isActive: true,
        previewTag: 'Social Kit',
        icon: Icons.trending_up_rounded,
      ),
      ServiceListing(
        serviceId: 'svc_1045',
        providerId: 'u_kiran03',
        providerName: 'Kiran Shehbaz',
        categoryId: 'content-writing',
        categoryLabel: 'Writing',
        title: 'Blog & SEO Copywriting',
        description:
            'Well-researched SEO blog articles and product descriptions with clean formatting.',
        priceMinPkr: 1500,
        priceMaxPkr: 3500,
        pricingUnit: 'job',
        deliveryMode: 'Remote',
        ratingAvg: 4.7,
        orderCount: 25,
        status: ListingStatus.active,
        isActive: true,
        previewTag: 'SEO Article',
        icon: Icons.article_outlined,
      ),
      ServiceListing(
        serviceId: 'svc_1046',
        providerId: 'u_ayesha01',
        providerName: 'Ayesha Younas',
        categoryId: 'makeup-beauty',
        categoryLabel: 'Makeup',
        title: 'Bridal & Party Makeup',
        description:
            'Soft glam and traditional bridal makeup using skin-safe products.',
        priceMinPkr: 4000,
        priceMaxPkr: 12000,
        pricingUnit: 'session',
        deliveryMode: 'Home / Local',
        ratingAvg: 4.8,
        orderCount: 17,
        status: ListingStatus.active,
        isActive: true,
        previewTag: 'Makeup Look',
        icon: Icons.auto_awesome_outlined,
      ),
      ServiceListing(
        serviceId: 'svc_1047',
        providerId: 'u_wajiha05',
        providerName: 'Wajiha Younas',
        categoryId: 'web-development',
        categoryLabel: 'Web Dev',
        title: 'Responsive Landing Page',
        description:
            'Mobile-first business landing page built cleanly for small brands.',
        priceMinPkr: 6500,
        priceMaxPkr: 14000,
        pricingUnit: 'project',
        deliveryMode: 'Remote',
        ratingAvg: 4.9,
        orderCount: 14,
        status: ListingStatus.active,
        isActive: true,
        previewTag: 'Web UI',
        icon: Icons.web_outlined,
      ),
      ServiceListing(
        serviceId: 'svc_1048',
        providerId: 'u_sara04',
        providerName: 'Sara Khan',
        categoryId: 'freelancing',
        categoryLabel: 'Freelancing',
        title: 'Fiverr & Upwork Profile Setup',
        description:
            'Profile bio optimization, gig thumbnail setup, and pricing strategy.',
        priceMinPkr: 2000,
        priceMaxPkr: 4000,
        pricingUnit: 'setup',
        deliveryMode: 'Remote',
        ratingAvg: 4.8,
        orderCount: 29,
        status: ListingStatus.active,
        isActive: true,
        previewTag: 'Gig Audit',
        icon: Icons.laptop_mac_outlined,
      ),
      // Pending service for Admin Moderation Queue (WF-14).
      ServiceListing(
        serviceId: 'svc_1099',
        providerId: 'u_kiran03',
        providerName: 'Sana R.',
        categoryId: 'content-writing',
        categoryLabel: 'Content Writing',
        title: 'SEO Blog Writing Service',
        description: 'Keyword-rich Urdu & English blog articles.',
        priceMinPkr: 1800,
        priceMaxPkr: 3000,
        pricingUnit: 'per job',
        deliveryMode: 'Remote',
        ratingAvg: 4.8,
        orderCount: 0,
        status: ListingStatus.pendingReview,
        isActive: true,
        previewTag: 'SEO Writing',
        icon: Icons.article_outlined,
      ),
    ]);

    _tutorials.addAll(const <TutorialItem>[
      TutorialItem(
        tutorialId: 'tut_305',
        teacherId: 'u_sara04',
        teacherName: 'Sara Khan',
        categoryId: 'graphic-design',
        categoryLabel: 'Graphic Design',
        title: 'Canva Logo Design for Freelancers',
        description: 'Step-by-step Canva brand grid & logo export guide.',
        level: 'Beginner',
        resourceType: 'Video',
        durationLabel: '28 mins',
        tags: <String>['canva', 'logo', 'fiverr'],
        status: ListingStatus.active,
        viewsCount: 184,
      ),
      TutorialItem(
        tutorialId: 'tut_306',
        teacherId: 'u_ayesha01',
        teacherName: 'Ayesha Younas',
        categoryId: 'stitching',
        categoryLabel: 'Stitching',
        title: 'Cutting & Collar Stitching',
        description: 'Precision neckline measurements and collar finishing.',
        level: 'Beginner',
        resourceType: 'Video',
        durationLabel: '26 mins',
        tags: <String>['stitching', 'collar'],
        status: ListingStatus.active,
        viewsCount: 142,
      ),
      TutorialItem(
        tutorialId: 'tut_307',
        teacherId: 'u_kiran03',
        teacherName: 'Kiran Shehbaz',
        categoryId: 'content-writing',
        categoryLabel: 'Writing',
        title: 'SEO Content Writing Kit',
        description: '18-page checklist for structuring high-ranking articles.',
        level: 'Beginner',
        resourceType: 'PDF',
        durationLabel: '18 pg',
        tags: <String>['seo', 'writing'],
        status: ListingStatus.active,
        viewsCount: 96,
      ),
      TutorialItem(
        tutorialId: 'tut_308',
        teacherId: 'u_wajiha05',
        teacherName: 'Wajiha Younas',
        categoryId: 'web-development',
        categoryLabel: 'Web Dev',
        title: 'Flutter Basics for Women',
        description: 'Build your first Material 3 mobile screen in Dart.',
        level: 'Intermediate',
        resourceType: 'Video',
        durationLabel: '45 mins',
        tags: <String>['flutter', 'dart'],
        status: ListingStatus.active,
        viewsCount: 210,
      ),
      TutorialItem(
        tutorialId: 'tut_309',
        teacherId: 'u_sara04',
        teacherName: 'Ms. Sara Khan',
        categoryId: 'makeup-beauty',
        categoryLabel: 'Makeup',
        title: 'Bridal Mehndi & Makeup Basics',
        description: 'Skin prep, foundation matching & traditional mehndi lines.',
        level: 'Beginner',
        resourceType: 'Video',
        durationLabel: '32 mins',
        tags: <String>['makeup', 'bridal'],
        status: ListingStatus.active,
        viewsCount: 175,
      ),
      TutorialItem(
        tutorialId: 'tut_311',
        teacherId: 'u_sara04',
        teacherName: 'Sara Khan',
        categoryId: 'freelancing',
        categoryLabel: 'Freelancing',
        title: 'Fiverr Gig Checklist',
        description: '12-page guide to writing your first Fiverr gig.',
        level: 'Beginner',
        resourceType: 'PDF',
        durationLabel: '12 pg',
        tags: <String>['fiverr', 'freelancing'],
        status: ListingStatus.active,
        viewsCount: 240,
      ),
      // Pending tutorial for Admin Moderation Queue (WF-14).
      TutorialItem(
        tutorialId: 'tut_399',
        teacherId: 'u_sara04',
        teacherName: 'Hina B.',
        categoryId: 'graphic-design',
        categoryLabel: 'Graphic Design',
        title: 'Canva Thumbnail Tutorial',
        description: 'Eye-catching YouTube & Fiverr thumbnail layouts.',
        level: 'Beginner',
        resourceType: 'Video',
        durationLabel: '19 mins',
        tags: <String>['canva', 'thumbnail'],
        status: ListingStatus.pendingReview,
        viewsCount: 0,
      ),
    ]);

    _requests.addAll(const <ServiceRequest>[
      ServiceRequest(
        requestId: 'req_8821',
        serviceId: 'svc_1042',
        serviceTitle: 'Custom Bridal Stitching',
        customerId: 'u_usman09',
        customerName: 'Usman A. (Customer)',
        providerId: 'u_ayesha01',
        providerName: 'Ayesha Younas',
        categoryId: 'stitching',
        requestNote: 'Need 2 stitched suits for family wedding.',
        preferredDate: '12 Jan 2027',
        deliveryMode: 'Home / Local',
        status: RequestStatus.pending,
        quotedPricePkr: 2200,
      ),
      ServiceRequest(
        requestId: 'req_8822',
        serviceId: 'svc_1043',
        serviceTitle: 'Logo & Brand Kit',
        customerId: 'u_ayesha01',
        customerName: 'Ayesha Younas',
        providerId: 'u_sara04',
        providerName: 'Sara Khan',
        categoryId: 'graphic-design',
        requestNote: 'Pastel boutique logo with packaging tags.',
        preferredDate: '18 Jan 2027',
        deliveryMode: 'Remote',
        status: RequestStatus.accepted,
        quotedPricePkr: 3500,
      ),
      ServiceRequest(
        requestId: 'req_8823',
        serviceId: 'svc_1046',
        serviceTitle: 'Party Makeup Booking',
        customerId: 'u_usman09',
        customerName: 'Hira M.',
        providerId: 'u_ayesha01',
        providerName: 'Ayesha Younas',
        categoryId: 'makeup-beauty',
        requestNote: 'Soft glam makeup session.',
        preferredDate: '04 Jan 2027',
        deliveryMode: 'Home / Local',
        status: RequestStatus.completed,
        quotedPricePkr: 4000,
        rating: 5,
        reviewComment: 'Neat and punctual work!',
      ),
    ]);

    _conversations.addAll(const <ChatConversation>[
      ChatConversation(
        conversationId: 'conv_01',
        participantIds: <String>['u_ayesha01', 'u_usman09'],
        peerId: 'u_usman09',
        peerName: 'Usman Ali',
        isPeerOnline: true,
        contextType: 'request',
        contextId: 'req_8821',
        contextTitle: 'Re: Custom Bridal Stitching',
        contextStatus: 'Accepted',
        lastMessage: 'Received! Estimated quote: PKR 2,200/suit.',
        lastAtLabel: '10:06 AM',
        unreadCount: 1,
        messages: <ChatMessage>[
          ChatMessage(
            messageId: 'm1',
            senderId: 'u_usman09',
            text: 'Assalam-o-Alaikum! Can you stitch 2 suits by 15 Jan?',
            sentAtLabel: '10:02 AM',
            isRead: true,
          ),
          ChatMessage(
            messageId: 'm2',
            senderId: 'u_ayesha01',
            text: 'W.Salam! Yes, please share design photo & measurements.',
            sentAtLabel: '10:04 AM',
            isRead: true,
          ),
          ChatMessage(
            messageId: 'm3',
            senderId: 'u_usman09',
            text: 'Here is the lace sample.',
            sentAtLabel: '10:05 AM',
            attachmentLabel: 'lace_sample.jpg',
            isRead: true,
          ),
          ChatMessage(
            messageId: 'm4',
            senderId: 'u_ayesha01',
            text: 'Received! Estimated quote: PKR 2,200/suit.',
            sentAtLabel: '10:06 AM',
            isRead: false,
          ),
        ],
      ),
      ChatConversation(
        conversationId: 'conv_02',
        participantIds: <String>['u_ayesha01', 'u_sara04'],
        peerId: 'u_sara04',
        peerName: 'Sara Khan (Tutor)',
        isPeerOnline: true,
        contextType: 'tutorial',
        contextId: 'tut_305',
        contextTitle: 'Canva Logo Design Q&A',
        contextStatus: 'Mentor',
        lastMessage: 'Sent the Illustrator tutorial PDF!',
        lastAtLabel: '42 min ago',
        unreadCount: 1,
        messages: <ChatMessage>[
          ChatMessage(
            messageId: 'm5',
            senderId: 'u_sara04',
            text: 'Sent the Illustrator tutorial PDF!',
            sentAtLabel: '42 min ago',
            attachmentLabel: 'illustrator_guide.pdf',
            isRead: false,
          ),
        ],
      ),
    ]);

    _notifications.addAll(const <AppNotification>[
      AppNotification(
        notificationId: 'n1',
        recipientId: 'u_ayesha01',
        type: 'request',
        title: 'New Service Request',
        body: 'Usman Ali requested Custom Stitching.',
        refType: 'service_request',
        refId: 'req_8821',
        isRead: false,
        isToday: true,
        timeLabel: '5 min ago • Push (FCM)',
      ),
      AppNotification(
        notificationId: 'n2',
        recipientId: 'u_ayesha01',
        type: 'chat',
        title: 'New Message from Sara K.',
        body: '"Sent the Illustrator tutorial PDF!"',
        refType: 'conversation',
        refId: 'conv_02',
        isRead: false,
        isToday: true,
        timeLabel: '42 min ago',
      ),
      AppNotification(
        notificationId: 'n3',
        recipientId: 'u_ayesha01',
        type: 'request',
        title: 'Request Accepted',
        body: 'Sara approved your Logo Design booking.',
        refType: 'service_request',
        refId: 'req_8822',
        isRead: true,
        isToday: true,
        timeLabel: '2 hrs ago',
      ),
      AppNotification(
        notificationId: 'n4',
        recipientId: 'u_ayesha01',
        type: 'admin',
        title: 'Listing Approved by Admin',
        body: '"Custom Bridal Stitching" is now live.',
        refType: 'service',
        refId: 'svc_1042',
        isRead: true,
        isToday: false,
        timeLabel: 'Yesterday',
      ),
    ]);
  }
}

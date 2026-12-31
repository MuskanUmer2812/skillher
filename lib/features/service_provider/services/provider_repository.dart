import 'dart:async';

import '../models/provider_models.dart';

/// Firestore collection and Firebase Storage paths for the SkillHer Service Provider module.
class FirebaseProviderSchema {
  FirebaseProviderSchema._();

  static const String serviceProvidersCollection = 'serviceProviders';
  static const String servicesCollection = 'services';
  static const String serviceRequestsCollection = 'serviceRequests';
  static const String chatsCollection = 'chats';
  static const String messagesSubcollection = 'messages';

  static String avatarStoragePath(String providerId) =>
      'serviceProviders/$providerId/profile/avatar.jpg';

  static String portfolioStoragePath(String providerId, String itemId) =>
      'serviceProviders/$providerId/portfolio/$itemId.jpg';

  static String serviceImageStoragePath(String providerId, String serviceId) =>
      'services/$providerId/$serviceId.jpg';
}

/// Abstract repository ready to swap between local sample data and live
/// Firebase Authentication + Cloud Firestore + Firebase Storage.
abstract class ServiceProviderRepository {
  Future<ProviderProfile> loadProfile({
    required String providerId,
    String? fallbackName,
    String? fallbackEmail,
    String? fallbackPhone,
  });

  Future<ProviderProfile> saveProfile(ProviderProfile profile);

  Future<ProviderImageRef> uploadImage({
    required String storagePath,
    required ProviderImageRef image,
  });

  Future<List<PortfolioWorkItem>> addPortfolioItem(
    String providerId,
    PortfolioWorkItem item,
  );

  Future<List<PortfolioWorkItem>> deletePortfolioItem(
    String providerId,
    String itemId,
  );

  Future<List<ProviderServiceModel>> fetchServices(String providerId);

  Future<ProviderServiceModel> saveService(ProviderServiceModel service);

  Future<void> deleteService(String serviceId);

  Future<void> toggleServiceStatus(String serviceId, bool isActive);

  Future<List<ServiceRequestOrder>> fetchRequests(String providerId);

  Stream<List<ServiceRequestOrder>> watchRequests(String providerId);

  Future<ServiceRequestOrder> updateRequestStatus({
    required String requestId,
    required OrderLifecycleStatus nextStatus,
    required String providerName,
  });

  Stream<List<ProviderChatThread>> watchChats(String providerId);

  Stream<List<ProviderChatMessage>> watchMessages(String chatId);

  Future<void> sendMessage({
    required String chatId,
    required ProviderChatMessage message,
  });

  void dispose();
}

/// Preloaded rich sample repository backed by in-memory reactive streams so all
/// 5 Service Provider screens run immediately offline and on Chrome, while
/// mirroring exact Firestore / Firebase Storage schemas.
class SampleServiceProviderRepository implements ServiceProviderRepository {
  SampleServiceProviderRepository({
    String initialProviderId = 'u_ayesha01',
    String initialName = 'Ayesha Younas',
    String initialEmail = 'ayesha@skillher.pk',
    String initialPhone = '+92 300 1234567',
    this.simulatedDelay = Duration.zero,
  }) {
    _seedData(
      providerId: initialProviderId,
      fullName: initialName,
      email: initialEmail,
      phone: initialPhone,
    );
  }

  final Duration simulatedDelay;

  late ProviderProfile _profile;
  final List<ProviderServiceModel> _services = <ProviderServiceModel>[];
  final List<ServiceRequestOrder> _requests = <ServiceRequestOrder>[];
  final List<ProviderChatThread> _chats = <ProviderChatThread>[];

  final StreamController<List<ServiceRequestOrder>> _requestsController =
      StreamController<List<ServiceRequestOrder>>.broadcast();
  final StreamController<List<ProviderChatThread>> _chatsController =
      StreamController<List<ProviderChatThread>>.broadcast();
  final Map<String, StreamController<List<ProviderChatMessage>>>
      _messageControllers =
      <String, StreamController<List<ProviderChatMessage>>>{};

  int _idSeed = 200;

  void _seedData({
    required String providerId,
    required String fullName,
    required String email,
    required String phone,
  }) {
    _profile = ProviderProfile(
      providerId: providerId,
      fullName: fullName,
      email: email,
      phone: phone,
      city: '',
      bio: '',
      isWoman: true,
      rating: 0.0,
      ratingCount: 0,
      skills: const <String>[],
      portfolio: const <PortfolioWorkItem>[],
      profileImage: null,
    );
    // Services, requests, and chats start empty (0) until real user activity occurs.
  }

  /// Helper used when a live customer submits a booking request to this provider.
  Future<void> receiveIncomingRequest(ServiceRequestOrder request) async {
    _requests.insert(0, request);
    _emitRequests();
  }

  Future<void> _simulateLatency() {
    if (simulatedDelay <= Duration.zero) {
      return Future<void>.value();
    }
    return Future<void>.delayed(simulatedDelay);
  }

  @override
  Future<ProviderProfile> loadProfile({
    required String providerId,
    String? fallbackName,
    String? fallbackEmail,
    String? fallbackPhone,
  }) async {
    await _simulateLatency();
    if (fallbackName != null &&
        fallbackName.trim().isNotEmpty &&
        _profile.providerId != providerId) {
      _profile = _profile.copyWith(
        fullName: fallbackName,
        email: fallbackEmail ?? _profile.email,
        phone: (fallbackPhone != null && fallbackPhone.trim().isNotEmpty)
            ? fallbackPhone
            : _profile.phone,
      );
    }
    return _profile;
  }

  @override
  Future<ProviderProfile> saveProfile(ProviderProfile profile) async {
    await _simulateLatency();
    _profile = profile;
    // In production Firestore:
    // await FirebaseFirestore.instance
    //     .collection(FirebaseProviderSchema.serviceProvidersCollection)
    //     .doc(profile.providerId)
    //     .set(profile.toFirestore(), SetOptions(merge: true));
    return _profile;
  }

  @override
  Future<ProviderImageRef> uploadImage({
    required String storagePath,
    required ProviderImageRef image,
  }) async {
    await _simulateLatency();
    // In production Firebase Storage:
    // final ref = FirebaseStorage.instance.ref(storagePath);
    // await ref.putData(bytes);
    // final downloadUrl = await ref.getDownloadURL();
    return ProviderImageRef(
      storagePath: storagePath,
      label: image.label,
      colorValue: image.colorValue,
      iconCodePoint: image.iconCodePoint,
      imageUrl: image.imageUrl,
    );
  }

  @override
  Future<List<PortfolioWorkItem>> addPortfolioItem(
    String providerId,
    PortfolioWorkItem item,
  ) async {
    await _simulateLatency();
    final updated = <PortfolioWorkItem>[item, ..._profile.portfolio];
    _profile = _profile.copyWith(portfolio: updated);
    return List<PortfolioWorkItem>.unmodifiable(updated);
  }

  @override
  Future<List<PortfolioWorkItem>> deletePortfolioItem(
    String providerId,
    String itemId,
  ) async {
    await _simulateLatency();
    final updated =
        _profile.portfolio.where((item) => item.id != itemId).toList();
    _profile = _profile.copyWith(portfolio: updated);
    return List<PortfolioWorkItem>.unmodifiable(updated);
  }

  @override
  Future<List<ProviderServiceModel>> fetchServices(String providerId) async {
    await _simulateLatency();
    return List<ProviderServiceModel>.unmodifiable(_services);
  }

  @override
  Future<ProviderServiceModel> saveService(ProviderServiceModel service) async {
    await _simulateLatency();
    final idx =
        _services.indexWhere((s) => s.serviceId == service.serviceId);
    if (idx != -1) {
      _services[idx] = service;
    } else {
      _services.insert(0, service);
    }
    // In production Firestore:
    // await FirebaseFirestore.instance
    //     .collection(FirebaseProviderSchema.servicesCollection)
    //     .doc(service.serviceId)
    //     .set(service.toFirestore(), SetOptions(merge: true));
    return service;
  }

  @override
  Future<void> deleteService(String serviceId) async {
    await _simulateLatency();
    _services.removeWhere((s) => s.serviceId == serviceId);
  }

  @override
  Future<void> toggleServiceStatus(String serviceId, bool isActive) async {
    await _simulateLatency();
    final idx = _services.indexWhere((s) => s.serviceId == serviceId);
    if (idx != -1) {
      _services[idx] = _services[idx].copyWith(isActive: isActive);
    }
  }

  @override
  Future<List<ServiceRequestOrder>> fetchRequests(String providerId) async {
    await _simulateLatency();
    return List<ServiceRequestOrder>.unmodifiable(_requests);
  }

  @override
  Future<ServiceRequestOrder> updateRequestStatus({
    required String requestId,
    required OrderLifecycleStatus nextStatus,
    required String providerName,
  }) async {
    await _simulateLatency();
    final idx = _requests.indexWhere((r) => r.requestId == requestId);
    if (idx == -1) {
      throw StateError('Service request "$requestId" not found.');
    }
    final current = _requests[idx];
    if (!current.status.canTransitionTo(nextStatus)) {
      throw StateError(
        'Invalid status transition from ${current.status.label} to ${nextStatus.label}.',
      );
    }
    final updated = current.copyWith(status: nextStatus);
    _requests[idx] = updated;
    _emitRequests();

    // Sync / auto-create chat thread in `"chats"` when request becomes Accepted.
    final chatIdx = _chats.indexWhere((c) => c.requestId == requestId);
    final systemNoteText = switch (nextStatus) {
      OrderLifecycleStatus.accepted =>
        'Request accepted by $providerName. Order is ready to start.',
      OrderLifecycleStatus.inProgress => 'Work started on this order.',
      OrderLifecycleStatus.delivered => 'Order marked as Delivered.',
      OrderLifecycleStatus.completed => 'Order marked as Completed!',
      OrderLifecycleStatus.declined => 'Request declined.',
      OrderLifecycleStatus.pending => 'Pending review.',
    };

    if (nextStatus == OrderLifecycleStatus.accepted && chatIdx == -1) {
      final newChatId = 'chat_${updated.requestId}';
      final welcomeMessage = ProviderChatMessage(
        messageId: 'm_${++_idSeed}',
        senderId: updated.providerId,
        senderName: providerName,
        isFromProvider: true,
        text: systemNoteText,
        sentAtLabel: 'Just now',
        isSystemNote: true,
      );
      final thread = ProviderChatThread(
        chatId: newChatId,
        requestId: updated.requestId,
        providerId: updated.providerId,
        customerId: updated.customerId,
        customerName: updated.customerName,
        serviceTitle: updated.serviceTitle,
        orderStatus: nextStatus,
        lastMessage: welcomeMessage.text,
        lastAtLabel: 'Just now',
        unreadCount: 0,
        messages: <ProviderChatMessage>[welcomeMessage],
      );
      _chats.insert(0, thread);
      _emitChats();
      _emitMessages(newChatId, thread.messages);
    } else if (chatIdx != -1) {
      final existing = _chats[chatIdx];
      final statusMsg = ProviderChatMessage(
        messageId: 'm_${++_idSeed}',
        senderId: updated.providerId,
        senderName: providerName,
        isFromProvider: true,
        text: systemNoteText,
        sentAtLabel: 'Just now',
        isSystemNote: true,
      );
      final newMessages = <ProviderChatMessage>[
        ...existing.messages,
        statusMsg,
      ];
      _chats[chatIdx] = existing.copyWith(
        orderStatus: nextStatus,
        lastMessage: systemNoteText,
        lastAtLabel: 'Just now',
        messages: newMessages,
      );
      _emitChats();
      _emitMessages(existing.chatId, newMessages);
    }

    return updated;
  }

  @override
  Stream<List<ServiceRequestOrder>> watchRequests(String providerId) async* {
    yield List<ServiceRequestOrder>.unmodifiable(_requests);
    yield* _requestsController.stream;
  }

  @override
  Stream<List<ProviderChatThread>> watchChats(String providerId) async* {
    yield List<ProviderChatThread>.unmodifiable(_chats);
    yield* _chatsController.stream;
  }

  @override
  Stream<List<ProviderChatMessage>> watchMessages(String chatId) async* {
    final idx = _chats.indexWhere((c) => c.chatId == chatId);
    yield idx == -1
        ? const <ProviderChatMessage>[]
        : List<ProviderChatMessage>.unmodifiable(_chats[idx].messages);
    final controller = _messageControllers.putIfAbsent(
      chatId,
      () => StreamController<List<ProviderChatMessage>>.broadcast(),
    );
    yield* controller.stream;
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required ProviderChatMessage message,
  }) async {
    await _simulateLatency();
    final idx = _chats.indexWhere((c) => c.chatId == chatId);
    if (idx == -1) return;
    final thread = _chats[idx];
    final updatedMessages = <ProviderChatMessage>[
      ...thread.messages,
      message,
    ];
    _chats[idx] = thread.copyWith(
      lastMessage: message.text,
      lastAtLabel: message.sentAtLabel,
      unreadCount: 0,
      messages: updatedMessages,
    );
    _emitChats();
    _emitMessages(chatId, updatedMessages);
  }

  void _emitRequests() {
    if (!_requestsController.isClosed) {
      _requestsController.add(List<ServiceRequestOrder>.unmodifiable(_requests));
    }
  }

  void _emitChats() {
    if (!_chatsController.isClosed) {
      _chatsController.add(List<ProviderChatThread>.unmodifiable(_chats));
    }
  }

  void _emitMessages(String chatId, List<ProviderChatMessage> messages) {
    final ctrl = _messageControllers[chatId];
    if (ctrl != null && !ctrl.isClosed) {
      ctrl.add(List<ProviderChatMessage>.unmodifiable(messages));
    }
  }

  @override
  void dispose() {
    _requestsController.close();
    _chatsController.close();
    for (final ctrl in _messageControllers.values) {
      ctrl.close();
    }
    _messageControllers.clear();
  }
}

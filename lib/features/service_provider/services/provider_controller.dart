import 'dart:async';

import 'package:flutter/material.dart';

import '../models/provider_models.dart';
import 'provider_repository.dart';

/// Action result returning success state and user-facing feedback text.
typedef ProviderActionResult = ({bool ok, String message});

/// Reactive controller managing all 5 Service Provider screens, form saves,
/// loading states, error handling, and real-time simulated Firestore streams.
class ServiceProviderController extends ChangeNotifier {
  ServiceProviderController({
    required ServiceProviderRepository repository,
    required this.providerId,
    this.initialName,
    this.initialEmail,
    this.initialPhone,
  }) : _repository = repository {
    _requestsSub = _repository.watchRequests(providerId).listen((reqs) {
      _requests = reqs;
      notifyListeners();
    });
    _chatsSub = _repository.watchChats(providerId).listen((threads) {
      _chats = threads;
      notifyListeners();
    });
  }

  final ServiceProviderRepository _repository;
  final String providerId;
  final String? initialName;
  final String? initialEmail;
  final String? initialPhone;

  StreamSubscription<List<ServiceRequestOrder>>? _requestsSub;
  StreamSubscription<List<ProviderChatThread>>? _chatsSub;
  int _counter = 500;

  bool _isInitialLoading = true;
  bool _isBusy = false;
  String? _loadError;

  ProviderProfile? _profile;
  List<ProviderServiceModel> _services = <ProviderServiceModel>[];
  List<ServiceRequestOrder> _requests = <ServiceRequestOrder>[];
  List<ProviderChatThread> _chats = <ProviderChatThread>[];

  bool get isInitialLoading => _isInitialLoading;
  bool get isBusy => _isBusy;
  String? get loadError => _loadError;

  ProviderProfile? get profile => _profile;
  List<ProviderServiceModel> get services =>
      List<ProviderServiceModel>.unmodifiable(_services);
  List<ServiceRequestOrder> get requests =>
      List<ServiceRequestOrder>.unmodifiable(_requests);
  List<ProviderChatThread> get chats =>
      List<ProviderChatThread>.unmodifiable(_chats);

  /// Customers whose service requests were accepted (or progressed further).
  List<ProviderChatThread> get acceptedCustomerChats => _chats
      .where(
        (c) =>
            c.orderStatus == OrderLifecycleStatus.accepted ||
            c.orderStatus == OrderLifecycleStatus.inProgress ||
            c.orderStatus == OrderLifecycleStatus.delivered ||
            c.orderStatus == OrderLifecycleStatus.completed,
      )
      .toList();

  // Dashboard metrics
  int get totalServicesCount => _services.length;
  int get activeServicesCount => _services.where((s) => s.isActive).length;
  int get pendingRequestsCount =>
      _requests.where((r) => r.status == OrderLifecycleStatus.pending).length;
  int get activeOrdersCount =>
      _requests.where((r) => r.status.isActiveOrder).length;
  int get completedOrdersCount =>
      _requests.where((r) => r.status == OrderLifecycleStatus.completed).length;

  List<ServiceRequestOrder> requestsForTab(OrderLifecycleStatus tab) {
    if (tab == OrderLifecycleStatus.accepted) {
      // Keeps Accepted, In Progress & Delivered orders visible in the Accepted pipeline
      // until marked Completed.
      return _requests.where((r) => r.status.isActiveOrder).toList();
    }
    return _requests.where((r) => r.status == tab).toList();
  }

  Stream<List<ProviderChatMessage>> watchMessages(String chatId) =>
      _repository.watchMessages(chatId);

  Future<void> initialize() async {
    _isInitialLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _repository.loadProfile(
          providerId: providerId,
          fallbackName: initialName,
          fallbackEmail: initialEmail,
          fallbackPhone: initialPhone,
        ),
        _repository.fetchServices(providerId),
        _repository.fetchRequests(providerId),
      ]);
      _profile = results[0] as ProviderProfile;
      _services = results[1] as List<ProviderServiceModel>;
      _requests = results[2] as List<ServiceRequestOrder>;
    } catch (e) {
      _loadError = 'Unable to load Service Provider data: $e';
    } finally {
      _isInitialLoading = false;
      notifyListeners();
    }
  }

  Future<ProviderActionResult> saveProfileDetails({
    required String fullName,
    required String city,
    required String phone,
    required String bio,
    required List<String> skills,
    ProviderImageRef? profileImage,
  }) async {
    if (_profile == null) {
      return (ok: false, message: 'Profile not loaded yet.');
    }
    if (!ProviderSkillCategories.isAllowedText(bio) ||
        skills.any((s) => !ProviderSkillCategories.isAllowedText(s))) {
      return (
        ok: false,
        message: 'Cooking / recipe skills are excluded from SkillHer.',
      );
    }

    _isBusy = true;
    notifyListeners();
    try {
      var uploadedAvatar = profileImage ?? _profile!.profileImage;
      if (uploadedAvatar != null) {
        uploadedAvatar = await _repository.uploadImage(
          storagePath: FirebaseProviderSchema.avatarStoragePath(providerId),
          image: uploadedAvatar,
        );
      }

      final updated = _profile!.copyWith(
        fullName: fullName.trim(),
        city: city.trim(),
        phone: phone.trim(),
        bio: bio.trim(),
        skills: skills,
        profileImage: uploadedAvatar,
      );
      _profile = await _repository.saveProfile(updated);
      return (
        ok: true,
        message:
            'Profile saved to serviceProviders (${_profile!.completionPercentage}% complete).',
      );
    } catch (e) {
      return (ok: false, message: 'Failed to save profile: $e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<ProviderActionResult> addPortfolioWork({
    required String title,
    required String description,
    required String category,
    required ProviderImageRef image,
  }) async {
    if (_profile == null) {
      return (ok: false, message: 'Profile not loaded yet.');
    }
    if (!ProviderSkillCategories.isAllowedText(title) ||
        !ProviderSkillCategories.isAllowedText(description)) {
      return (
        ok: false,
        message: 'Cooking / recipe items are not permitted on SkillHer.',
      );
    }

    _isBusy = true;
    notifyListeners();
    try {
      final itemId = 'pf_${++_counter}';
      final uploadedImage = await _repository.uploadImage(
        storagePath:
            FirebaseProviderSchema.portfolioStoragePath(providerId, itemId),
        image: image,
      );
      final item = PortfolioWorkItem(
        id: itemId,
        providerId: providerId,
        title: title.trim(),
        description: description.trim(),
        category: category,
        image: uploadedImage,
        createdAtLabel: 'Just now',
      );
      final updatedPortfolio =
          await _repository.addPortfolioItem(providerId, item);
      _profile = _profile!.copyWith(portfolio: updatedPortfolio);
      return (ok: true, message: '"${item.title}" added to portfolio.');
    } catch (e) {
      return (ok: false, message: 'Failed to upload portfolio image: $e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<ProviderActionResult> removePortfolioWork(String itemId) async {
    if (_profile == null) {
      return (ok: false, message: 'Profile not loaded yet.');
    }
    _isBusy = true;
    notifyListeners();
    try {
      final updatedPortfolio =
          await _repository.deletePortfolioItem(providerId, itemId);
      _profile = _profile!.copyWith(portfolio: updatedPortfolio);
      return (ok: true, message: 'Portfolio item deleted.');
    } catch (e) {
      return (ok: false, message: 'Unable to delete portfolio item: $e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<ProviderActionResult> saveServiceListing({
    String? existingServiceId,
    required String title,
    required String category,
    required String description,
    required int pricePkr,
    required String deliveryTime,
    required ProviderImageRef image,
    bool isActive = true,
  }) async {
    if (!ProviderSkillCategories.isAllowedText(title) ||
        !ProviderSkillCategories.isAllowedText(category) ||
        !ProviderSkillCategories.isAllowedText(description)) {
      return (
        ok: false,
        message: 'Cooking / recipe services are excluded on SkillHer.',
      );
    }

    _isBusy = true;
    notifyListeners();
    try {
      final id = existingServiceId ?? 'srv_${++_counter}';
      final uploadedImage = await _repository.uploadImage(
        storagePath:
            FirebaseProviderSchema.serviceImageStoragePath(providerId, id),
        image: image,
      );

      final model = ProviderServiceModel(
        serviceId: id,
        providerId: providerId,
        title: title.trim(),
        category: category,
        description: description.trim(),
        pricePkr: pricePkr,
        deliveryTime: deliveryTime.trim(),
        image: uploadedImage,
        isActive: isActive,
        createdAtLabel: isActive ? 'Active listing' : 'Paused',
      );
      await _repository.saveService(model);
      _services = await _repository.fetchServices(providerId);
      return (
        ok: true,
        message: existingServiceId == null
            ? 'Published "${model.title}" to services collection.'
            : 'Updated "${model.title}".',
      );
    } catch (e) {
      return (ok: false, message: 'Error saving service: $e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<ProviderActionResult> toggleServiceActive(
    ProviderServiceModel service,
  ) async {
    _isBusy = true;
    notifyListeners();
    try {
      final nextState = !service.isActive;
      await _repository.toggleServiceStatus(service.serviceId, nextState);
      _services = await _repository.fetchServices(providerId);
      return (
        ok: true,
        message: nextState
            ? '"${service.title}" is now Active.'
            : '"${service.title}" paused.',
      );
    } catch (e) {
      return (ok: false, message: 'Failed to update status: $e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<ProviderActionResult> removeService(ProviderServiceModel service) async {
    _isBusy = true;
    notifyListeners();
    try {
      await _repository.deleteService(service.serviceId);
      _services = await _repository.fetchServices(providerId);
      return (ok: true, message: 'Deleted "${service.title}".');
    } catch (e) {
      return (ok: false, message: 'Failed to delete service: $e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<ProviderActionResult> updateOrderLifecycle({
    required String requestId,
    required OrderLifecycleStatus nextStatus,
  }) async {
    _isBusy = true;
    notifyListeners();
    try {
      final updated = await _repository.updateRequestStatus(
        requestId: requestId,
        nextStatus: nextStatus,
        providerName: _profile?.fullName ?? 'Provider',
      );
      _requests = await _repository.fetchRequests(providerId);
      return (
        ok: true,
        message: 'Order #${updated.requestId} marked as ${nextStatus.label}.',
      );
    } catch (e) {
      return (ok: false, message: '$e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  ProviderChatThread? findChatForRequest(String requestId) {
    for (final c in _chats) {
      if (c.requestId == requestId) return c;
    }
    return null;
  }

  ServiceRequestOrder? findRequestById(String requestId) {
    for (final r in _requests) {
      if (r.requestId == requestId) return r;
    }
    return null;
  }

  /// Adds an incoming customer service request and refreshes controller state.
  Future<void> addIncomingRequest(ServiceRequestOrder request) async {
    final repo = _repository;
    if (repo is SampleServiceProviderRepository) {
      await repo.receiveIncomingRequest(request);
      _requests = await _repository.fetchRequests(providerId);
      notifyListeners();
    }
  }

  Future<ProviderActionResult> sendChatText({
    required String chatId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return (ok: false, message: 'Please enter a message before sending.');
    }
    try {
      final msg = ProviderChatMessage(
        messageId: 'msg_${++_counter}',
        senderId: providerId,
        senderName: _profile?.fullName ?? 'Service Provider',
        isFromProvider: true,
        text: trimmed,
        sentAtLabel: 'Just now',
      );
      await _repository.sendMessage(chatId: chatId, message: msg);
      return (ok: true, message: 'Message sent.');
    } catch (e) {
      return (ok: false, message: 'Failed to send message: $e');
    }
  }

  @override
  void dispose() {
    _requestsSub?.cancel();
    _chatsSub?.cancel();
    _repository.dispose();
    super.dispose();
  }
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../../service_provider/models/provider_models.dart';
import '../models/customer_models.dart';
import 'customer_repository.dart';

typedef CustomerActionResult = ({bool ok, String message});

/// State controller coordinating Guest browsing, filters, authentication state,
/// booking requests (`serviceRequests`), and accepted provider chats (`chats`).
class CustomerController extends ChangeNotifier {
  CustomerController({
    required CustomerRepository repository,
    CustomerUserSession? initialSession,
  })  : _repository = repository,
        _session = initialSession;

  final CustomerRepository _repository;
  CustomerUserSession? _session;
  StreamSubscription<List<CustomerServiceRequest>>? _requestsSub;
  StreamSubscription<List<CustomerChatThread>>? _chatsSub;

  int _idSeed = 600;
  bool _isLoading = true;
  bool _isBusy = false;
  String? _loadError;

  List<CustomerServiceItem> _allServices = <CustomerServiceItem>[];
  List<CustomerServiceRequest> _requests = <CustomerServiceRequest>[];
  List<CustomerChatThread> _chats = <CustomerChatThread>[];

  // Search & Filters state
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedCity;
  String _priceBand = 'All'; // 'All' | 'Under 3,000' | '3,000 - 6,000' | '6,000+'

  bool get isLoading => _isLoading;
  bool get isBusy => _isBusy;
  String? get loadError => _loadError;
  bool get isLoggedIn => _session != null;
  CustomerUserSession? get session => _session;

  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get selectedCity => _selectedCity;
  String get priceBand => _priceBand;

  List<CustomerServiceItem> get featuredServices =>
      _allServices.where((s) => s.isFeatured).toList();

  List<CustomerServiceItem> get popularServices =>
      _allServices.where((s) => s.isPopular).toList();

  List<String> get availableCities {
    final set = _allServices.map((s) => s.city).toSet().toList()..sort();
    return set;
  }

  List<CustomerServiceItem> get filteredServices {
    final query = _searchQuery.trim().toLowerCase();
    return _allServices.where((s) {
      final matchesSearch = query.isEmpty ||
          s.title.toLowerCase().contains(query) ||
          s.category.toLowerCase().contains(query) ||
          s.providerName.toLowerCase().contains(query) ||
          s.city.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == null || s.category == _selectedCategory;
      final matchesCity = _selectedCity == null || s.city == _selectedCity;
      final matchesPrice = switch (_priceBand) {
        'Under 3,000' => s.pricePkr < 3000,
        '3,000 - 6,000' => s.pricePkr >= 3000 && s.pricePkr <= 6000,
        '6,000+' => s.pricePkr > 6000,
        _ => true,
      };
      return matchesSearch && matchesCategory && matchesCity && matchesPrice;
    }).toList();
  }

  List<CustomerServiceRequest> get myRequests =>
      _session == null ? const [] : List.unmodifiable(_requests);

  List<CustomerChatThread> get acceptedChats =>
      _session == null ? const [] : List.unmodifiable(_chats);

  Future<void> initialize() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      _allServices = await _repository.fetchServices();
      if (_session != null) {
        _subscribeCustomerStreams(_session!.userId);
      }
    } catch (e) {
      _loadError = 'Unable to load services: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _subscribeCustomerStreams(String customerId) {
    _requestsSub?.cancel();
    _chatsSub?.cancel();
    _requestsSub = _repository.watchRequests(customerId).listen((reqs) {
      _requests = reqs;
      notifyListeners();
    });
    _chatsSub = _repository.watchChats(customerId).listen((threads) {
      _chats = threads;
      notifyListeners();
    });
  }

  void setSession(CustomerUserSession session) {
    _session = session;
    _subscribeCustomerStreams(session.userId);
    notifyListeners();
  }

  void signOutToGuest() {
    _requestsSub?.cancel();
    _chatsSub?.cancel();
    _session = null;
    _requests = <CustomerServiceRequest>[];
    _chats = <CustomerChatThread>[];
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setCity(String? city) {
    _selectedCity = city;
    notifyListeners();
  }

  void setPriceBand(String band) {
    _priceBand = band;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedCity = null;
    _priceBand = 'All';
    notifyListeners();
  }

  Future<CustomerProviderProfile?> loadProviderProfile(String providerId) =>
      _repository.fetchProviderProfile(providerId);

  CustomerChatThread? findAcceptedChatForProvider(String providerId) {
    if (!isLoggedIn) return null;
    for (final c in _chats) {
      if (c.providerId == providerId) return c;
    }
    return null;
  }

  /// Submits a service booking request (only allowed when logged in).
  Future<CustomerActionResult> submitBookingRequest({
    required CustomerServiceItem service,
    required String message,
    required String preferredDate,
    required int budgetPkr,
  }) async {
    final user = _session;
    if (user == null) {
      return (
        ok: false,
        message: 'Please Register or Login before sending a service request.',
      );
    }
    if (!CustomerSkillCategories.isAllowed(message)) {
      return (
        ok: false,
        message: 'Cooking / recipe requests are not supported on SkillHer.',
      );
    }

    _isBusy = true;
    notifyListeners();
    try {
      final req = CustomerServiceRequest(
        requestId: 'creq_${++_idSeed}',
        customerId: user.userId,
        customerName: user.fullName,
        providerId: service.providerId,
        providerName: service.providerName,
        serviceId: service.serviceId,
        serviceTitle: service.title,
        message: message.trim(),
        dateLabel: preferredDate.trim(),
        budgetPkr: budgetPkr,
        status: OrderLifecycleStatus.pending,
      );
      await _repository.submitServiceRequest(req);
      return (
        ok: true,
        message:
            'Request sent to ${service.providerName} (Status: Pending).',
      );
    } catch (e) {
      return (ok: false, message: 'Failed to submit request: $e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  /// Simulates/executes provider status updates (Pending -> Accepted -> In Progress -> Delivered -> Completed).
  Future<CustomerActionResult> advanceRequestStatus({
    required String requestId,
    required OrderLifecycleStatus nextStatus,
  }) async {
    _isBusy = true;
    notifyListeners();
    try {
      await _repository.updateRequestStatus(
        requestId: requestId,
        nextStatus: nextStatus,
      );
      return (
        ok: true,
        message: 'Request updated to ${nextStatus.label}.',
      );
    } catch (e) {
      return (ok: false, message: '$e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Stream<List<CustomerChatMessage>> watchMessages(String chatId) =>
      _repository.watchMessages(chatId);

  Future<CustomerActionResult> sendChatMessage({
    required String chatId,
    required String text,
  }) async {
    final user = _session;
    if (user == null) {
      return (ok: false, message: 'Please log in to send chat messages.');
    }
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return (ok: false, message: 'Please enter a message.');
    }
    await _repository.sendMessage(
      chatId: chatId,
      message: CustomerChatMessage(
        messageId: 'cmsg_${++_idSeed}',
        senderId: user.userId,
        isFromCustomer: true,
        text: trimmed,
        sentAtLabel: 'Just now',
      ),
    );
    return (ok: true, message: 'Message sent.');
  }

  @override
  void dispose() {
    _requestsSub?.cancel();
    _chatsSub?.cancel();
    _repository.dispose();
    super.dispose();
  }
}

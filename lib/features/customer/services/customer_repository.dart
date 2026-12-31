import 'dart:async';

import '../../service_provider/models/provider_models.dart';
import '../models/customer_models.dart';

/// Firebase-ready repository interface for Customer Guest browsing, requests, and chats.
abstract class CustomerRepository {
  Future<List<CustomerServiceItem>> fetchServices();

  Future<CustomerProviderProfile?> fetchProviderProfile(String providerId);

  Future<List<CustomerServiceRequest>> fetchRequestsForCustomer(
    String customerId,
  );

  Future<CustomerServiceRequest> submitServiceRequest(
    CustomerServiceRequest request,
  );

  Future<CustomerServiceRequest> updateRequestStatus({
    required String requestId,
    required OrderLifecycleStatus nextStatus,
  });

  Stream<List<CustomerServiceRequest>> watchRequests(String customerId);

  Stream<List<CustomerChatThread>> watchChats(String customerId);

  Stream<List<CustomerChatMessage>> watchMessages(String chatId);

  Future<void> sendMessage({
    required String chatId,
    required CustomerChatMessage message,
  });

  void dispose();
}

/// Offline / Chrome sample repository keeping a Firebase-ready catalog structure.
/// Starts empty by default (`preloadSampleData = false`) with zero pre-filled
/// providers/services until published (pass `preloadSampleData: true` for catalog tests).
class SampleCustomerRepository implements CustomerRepository {
  SampleCustomerRepository({
    this.simulatedDelay = Duration.zero,
    this.preloadSampleData = false,
  }) {
    if (preloadSampleData) {
      _seedCatalog();
    }
  }

  final Duration simulatedDelay;
  final bool preloadSampleData;

  final Map<String, CustomerProviderProfile> _providers =
      <String, CustomerProviderProfile>{};
  final List<CustomerServiceItem> _services = <CustomerServiceItem>[];
  final List<CustomerServiceRequest> _requests = <CustomerServiceRequest>[];
  final List<CustomerChatThread> _chats = <CustomerChatThread>[];

  final StreamController<List<CustomerServiceRequest>> _requestsCtrl =
      StreamController<List<CustomerServiceRequest>>.broadcast();
  final StreamController<List<CustomerChatThread>> _chatsCtrl =
      StreamController<List<CustomerChatThread>>.broadcast();
  final Map<String, StreamController<List<CustomerChatMessage>>> _msgCtrls =
      <String, StreamController<List<CustomerChatMessage>>>{};

  int _idSeed = 400;

  void _seedCatalog() {
    _providers.addAll(<String, CustomerProviderProfile>{
      'prov_ayesha': const CustomerProviderProfile(
        providerId: 'prov_ayesha',
        fullName: 'Ayesha Younas',
        city: 'Lahore',
        bio:
            '5+ years stitching formal outfits, bridal lehngas & boutique wear with custom measurements and reliable delivery.',
        rating: 4.9,
        reviewCount: 28,
        skills: <String>['Stitching', 'Makeup'],
        portfolio: <PortfolioWorkItem>[
          PortfolioWorkItem(
            id: 'cpf_1',
            providerId: 'prov_ayesha',
            title: 'Bridal Lehnga Handwork',
            description: 'Silk lining with custom pearl and scalloped lace work.',
            category: 'Stitching',
            image: ProviderImageRef(
              storagePath: 'serviceProviders/prov_ayesha/portfolio/1.jpg',
              label: 'Bridal Stitching Sample',
              colorValue: 0xFF3730A3,
              iconCodePoint: 0xe15c,
            ),
            createdAtLabel: 'Featured Work',
          ),
          PortfolioWorkItem(
            id: 'cpf_2',
            providerId: 'prov_ayesha',
            title: 'Formal Festive Suit',
            description: 'Tailored organza shirt and trouser finishing.',
            category: 'Stitching',
            image: ProviderImageRef(
              storagePath: 'serviceProviders/prov_ayesha/portfolio/2.jpg',
              label: 'Formal Tailoring',
              colorValue: 0xFF3730A3,
              iconCodePoint: 0xe15c,
            ),
            createdAtLabel: 'Portfolio Sample',
          ),
        ],
      ),
      'prov_hina': const CustomerProviderProfile(
        providerId: 'prov_hina',
        fullName: 'Hina Fatima',
        city: 'Islamabad',
        bio:
            'Certified bridal & festive mehndi artist specializing in Arabic, floral, and minimalist dulhan patterns.',
        rating: 4.8,
        reviewCount: 19,
        skills: <String>['Mehndi', 'Makeup'],
        portfolio: <PortfolioWorkItem>[
          PortfolioWorkItem(
            id: 'cpf_3',
            providerId: 'prov_hina',
            title: 'Floral Bridal Mehndi',
            description: 'Organic natural henna stain with intricate mandala work.',
            category: 'Mehndi',
            image: ProviderImageRef(
              storagePath: 'serviceProviders/prov_hina/portfolio/1.jpg',
              label: 'Mehndi Bridal Cone',
              colorValue: 0xFF3730A3,
              iconCodePoint: 0xe0aa,
            ),
            createdAtLabel: 'Featured Work',
          ),
        ],
      ),
      'prov_sana': const CustomerProviderProfile(
        providerId: 'prov_sana',
        fullName: 'Sana Tariq',
        city: 'Lahore',
        bio:
            'Professional bridal and party studio makeup artist using skin-safe dermatologist-approved products.',
        rating: 4.9,
        reviewCount: 34,
        skills: <String>['Makeup'],
        portfolio: <PortfolioWorkItem>[
          PortfolioWorkItem(
            id: 'cpf_4',
            providerId: 'prov_sana',
            title: 'Soft Glam Walima Look',
            description: 'Luminous skin finish and long-stay bridal eye glam.',
            category: 'Makeup',
            image: ProviderImageRef(
              storagePath: 'serviceProviders/prov_sana/portfolio/1.jpg',
              label: 'Soft Glam Studio',
              colorValue: 0xFF3730A3,
              iconCodePoint: 0xe0aa,
            ),
            createdAtLabel: 'Portfolio Sample',
          ),
        ],
      ),
      'prov_sara': const CustomerProviderProfile(
        providerId: 'prov_sara',
        fullName: 'Sara Khan',
        city: 'Karachi',
        bio:
            'Brand identity designer & Canva specialist creating logos, packaging tags, and social kits for startups.',
        rating: 4.8,
        reviewCount: 22,
        skills: <String>['Graphic Design', 'Freelancing'],
        portfolio: <PortfolioWorkItem>[
          PortfolioWorkItem(
            id: 'cpf_5',
            providerId: 'prov_sara',
            title: 'Boutique Brand Kit',
            description: 'Logo suite, hangtags, and Instagram story templates.',
            category: 'Graphic Design',
            image: ProviderImageRef(
              storagePath: 'serviceProviders/prov_sara/portfolio/1.jpg',
              label: 'Logo & Packaging',
              colorValue: 0xFF3730A3,
              iconCodePoint: 0xe467,
            ),
            createdAtLabel: 'Portfolio Sample',
          ),
        ],
      ),
      'prov_kiran': const CustomerProviderProfile(
        providerId: 'prov_kiran',
        fullName: 'Kiran Shehbaz',
        city: 'Peshawar',
        bio:
            'Experienced online tutor for Spoken English, academic writing, and SEO content skills.',
        rating: 4.7,
        reviewCount: 15,
        skills: <String>['Tutoring'],
        portfolio: <PortfolioWorkItem>[
          PortfolioWorkItem(
            id: 'cpf_6',
            providerId: 'prov_kiran',
            title: 'Spoken English Curriculum',
            description: 'Structured 1-on-1 weekly speaking & writing sessions.',
            category: 'Tutoring',
            image: ProviderImageRef(
              storagePath: 'serviceProviders/prov_kiran/portfolio/1.jpg',
              label: 'Tutoring Guide',
              colorValue: 0xFF3730A3,
              iconCodePoint: 0xe943,
            ),
            createdAtLabel: 'Course Plan',
          ),
        ],
      ),
      'prov_wajiha': const CustomerProviderProfile(
        providerId: 'prov_wajiha',
        fullName: 'Wajiha Younas',
        city: 'Bannu',
        bio:
            'Responsive web & mobile UI developer building modern websites for women-led businesses.',
        rating: 4.9,
        reviewCount: 18,
        skills: <String>['Web Dev', 'Freelancing'],
        portfolio: <PortfolioWorkItem>[
          PortfolioWorkItem(
            id: 'cpf_7',
            providerId: 'prov_wajiha',
            title: 'E-Commerce Store UI',
            description: 'Clean responsive landing and product storefront layout.',
            category: 'Web Dev',
            image: ProviderImageRef(
              storagePath: 'serviceProviders/prov_wajiha/portfolio/1.jpg',
              label: 'Web Design UI',
              colorValue: 0xFF3730A3,
              iconCodePoint: 0xe86f,
            ),
            createdAtLabel: 'Featured Project',
          ),
        ],
      ),
    });

    _services.addAll(const <CustomerServiceItem>[
      CustomerServiceItem(
        serviceId: 'cs_1',
        title: 'Custom Bridal Stitching',
        category: 'Stitching',
        description:
            'Custom tailoring for bridal lehngas, nikah dresses, and festive formal wear with personalized measurements.',
        pricePkr: 4500,
        deliveryTime: '5 Days',
        deliveryMode: 'At Home',
        city: 'Lahore',
        providerId: 'prov_ayesha',
        providerName: 'Ayesha Younas',
        providerRating: 4.9,
        isFeatured: true,
        isPopular: true,
        image: ProviderImageRef(
          storagePath: 'services/prov_ayesha/cs_1.jpg',
          label: 'Bridal Stitching',
          colorValue: 0xFF3730A3,
          iconCodePoint: 0xe15c,
        ),
      ),
      CustomerServiceItem(
        serviceId: 'cs_2',
        title: 'Bridal & Festive Mehndi Art',
        category: 'Mehndi',
        description:
            'Detailed Arabic and traditional floral henna patterns applied at home using natural organic cones.',
        pricePkr: 3000,
        deliveryTime: '1 Day',
        deliveryMode: 'At Home',
        city: 'Islamabad',
        providerId: 'prov_hina',
        providerName: 'Hina Fatima',
        providerRating: 4.8,
        isFeatured: true,
        isPopular: true,
        image: ProviderImageRef(
          storagePath: 'services/prov_hina/cs_2.jpg',
          label: 'Mehndi Art',
          colorValue: 0xFF3730A3,
          iconCodePoint: 0xe0aa,
        ),
      ),
      CustomerServiceItem(
        serviceId: 'cs_3',
        title: 'Soft Glam Bridal Makeup',
        category: 'Makeup',
        description:
            'Signature bridal and party makeup with skin prep, lashes, and dupatta pinning at your venue or studio.',
        pricePkr: 7500,
        deliveryTime: '1 Day',
        deliveryMode: 'At Home',
        city: 'Lahore',
        providerId: 'prov_sana',
        providerName: 'Sana Tariq',
        providerRating: 4.9,
        isFeatured: true,
        isPopular: false,
        image: ProviderImageRef(
          storagePath: 'services/prov_sana/cs_3.jpg',
          label: 'Bridal Makeup',
          colorValue: 0xFF3730A3,
          iconCodePoint: 0xe0aa,
        ),
      ),
      CustomerServiceItem(
        serviceId: 'cs_4',
        title: 'Boutique Logo & Brand Kit',
        category: 'Graphic Design',
        description:
            'Custom logo design, color guidelines, hangtags, and social templates delivered digitally.',
        pricePkr: 2800,
        deliveryTime: '3 Days',
        deliveryMode: 'Online',
        city: 'Karachi',
        providerId: 'prov_sara',
        providerName: 'Sara Khan',
        providerRating: 4.8,
        isFeatured: false,
        isPopular: true,
        image: ProviderImageRef(
          storagePath: 'services/prov_sara/cs_4.jpg',
          label: 'Brand Logo Kit',
          colorValue: 0xFF3730A3,
          iconCodePoint: 0xe467,
        ),
      ),
      CustomerServiceItem(
        serviceId: 'cs_5',
        title: 'English & Writing Tutoring',
        category: 'Tutoring',
        description:
            '1-on-1 live online tutoring sessions for spoken English fluency, grammar, and content writing basics.',
        pricePkr: 2000,
        deliveryTime: '4 Days',
        deliveryMode: 'Online',
        city: 'Peshawar',
        providerId: 'prov_kiran',
        providerName: 'Kiran Shehbaz',
        providerRating: 4.7,
        isFeatured: false,
        isPopular: true,
        image: ProviderImageRef(
          storagePath: 'services/prov_kiran/cs_5.jpg',
          label: 'Online Tutoring',
          colorValue: 0xFF3730A3,
          iconCodePoint: 0xe943,
        ),
      ),
      CustomerServiceItem(
        serviceId: 'cs_6',
        title: 'Responsive Website Landing UI',
        category: 'Web Dev',
        description:
            'Modern responsive landing page built with clean mobile layout and fast performance.',
        pricePkr: 8500,
        deliveryTime: '6 Days',
        deliveryMode: 'Online',
        city: 'Bannu',
        providerId: 'prov_wajiha',
        providerName: 'Wajiha Younas',
        providerRating: 4.9,
        isFeatured: true,
        isPopular: false,
        image: ProviderImageRef(
          storagePath: 'services/prov_wajiha/cs_6.jpg',
          label: 'Web Landing Page',
          colorValue: 0xFF3730A3,
          iconCodePoint: 0xe86f,
        ),
      ),
      CustomerServiceItem(
        serviceId: 'cs_7',
        title: 'Freelancing Profile & Gig Setup',
        category: 'Freelancing',
        description:
            'Complete profile optimization, gig pricing structure, and portfolio showcase guidance.',
        pricePkr: 2500,
        deliveryTime: '2 Days',
        deliveryMode: 'Online',
        city: 'Islamabad',
        providerId: 'prov_sara',
        providerName: 'Sara Khan',
        providerRating: 4.8,
        isFeatured: false,
        isPopular: true,
        image: ProviderImageRef(
          storagePath: 'services/prov_sara/cs_7.jpg',
          label: 'Freelancing Setup',
          colorValue: 0xFF3730A3,
          iconCodePoint: 0xe943,
        ),
      ),
    ]);
  }

  Future<void> _delay() {
    if (simulatedDelay <= Duration.zero) return Future<void>.value();
    return Future<void>.delayed(simulatedDelay);
  }

  @override
  Future<List<CustomerServiceItem>> fetchServices() async {
    await _delay();
    return List<CustomerServiceItem>.unmodifiable(
      _services.where(
        (s) =>
            CustomerSkillCategories.isAllowed(s.category) &&
            CustomerSkillCategories.isAllowed(s.title),
      ),
    );
  }

  @override
  Future<CustomerProviderProfile?> fetchProviderProfile(
    String providerId,
  ) async {
    await _delay();
    return _providers[providerId];
  }

  @override
  Future<List<CustomerServiceRequest>> fetchRequestsForCustomer(
    String customerId,
  ) async {
    await _delay();
    return _requests.where((r) => r.customerId == customerId).toList();
  }

  @override
  Future<CustomerServiceRequest> submitServiceRequest(
    CustomerServiceRequest request,
  ) async {
    await _delay();
    _requests.insert(0, request);
    _emitRequests();
    return request;
  }

  @override
  Future<CustomerServiceRequest> updateRequestStatus({
    required String requestId,
    required OrderLifecycleStatus nextStatus,
  }) async {
    await _delay();
    final idx = _requests.indexWhere((r) => r.requestId == requestId);
    if (idx == -1) {
      throw StateError('Request "$requestId" not found.');
    }
    final current = _requests[idx];
    if (!current.status.canTransitionTo(nextStatus)) {
      throw StateError(
        'Cannot transition request from ${current.status.label} to ${nextStatus.label}.',
      );
    }
    final updated = current.copyWith(status: nextStatus);
    _requests[idx] = updated;
    _emitRequests();

    final chatIdx = _chats.indexWhere((c) => c.requestId == requestId);
    if (nextStatus == OrderLifecycleStatus.accepted && chatIdx == -1) {
      final chatId = 'cchat_${updated.requestId}';
      final intro = CustomerChatMessage(
        messageId: 'cmsg_${++_idSeed}',
        senderId: updated.providerId,
        isFromCustomer: false,
        text:
            '${updated.providerName} accepted your request for "${updated.serviceTitle}". You can now chat here!',
        sentAtLabel: 'Just now',
        isSystemNote: true,
      );
      final thread = CustomerChatThread(
        chatId: chatId,
        requestId: updated.requestId,
        customerId: updated.customerId,
        providerId: updated.providerId,
        providerName: updated.providerName,
        serviceTitle: updated.serviceTitle,
        orderStatus: nextStatus,
        lastMessage: intro.text,
        lastAtLabel: 'Just now',
        messages: <CustomerChatMessage>[intro],
      );
      _chats.insert(0, thread);
      _emitChats();
      _emitMessages(chatId, thread.messages);
    } else if (chatIdx != -1) {
      final existing = _chats[chatIdx];
      final note = CustomerChatMessage(
        messageId: 'cmsg_${++_idSeed}',
        senderId: updated.providerId,
        isFromCustomer: false,
        text: 'Order status updated to ${nextStatus.label}.',
        sentAtLabel: 'Just now',
        isSystemNote: true,
      );
      final updatedMsgs = <CustomerChatMessage>[...existing.messages, note];
      _chats[chatIdx] = existing.copyWith(
        orderStatus: nextStatus,
        lastMessage: note.text,
        lastAtLabel: 'Just now',
        messages: updatedMsgs,
      );
      _emitChats();
      _emitMessages(existing.chatId, updatedMsgs);
    }

    return updated;
  }

  @override
  Stream<List<CustomerServiceRequest>> watchRequests(String customerId) async* {
    yield _requests.where((r) => r.customerId == customerId).toList();
    yield* _requestsCtrl.stream.map(
      (all) => all.where((r) => r.customerId == customerId).toList(),
    );
  }

  @override
  Stream<List<CustomerChatThread>> watchChats(String customerId) async* {
    yield _chats.where((c) => c.customerId == customerId).toList();
    yield* _chatsCtrl.stream.map(
      (all) => all.where((c) => c.customerId == customerId).toList(),
    );
  }

  @override
  Stream<List<CustomerChatMessage>> watchMessages(String chatId) async* {
    final idx = _chats.indexWhere((c) => c.chatId == chatId);
    yield idx == -1
        ? const <CustomerChatMessage>[]
        : List<CustomerChatMessage>.unmodifiable(_chats[idx].messages);
    final ctrl = _msgCtrls.putIfAbsent(
      chatId,
      () => StreamController<List<CustomerChatMessage>>.broadcast(),
    );
    yield* ctrl.stream;
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required CustomerChatMessage message,
  }) async {
    await _delay();
    final idx = _chats.indexWhere((c) => c.chatId == chatId);
    if (idx == -1) return;
    final current = _chats[idx];
    final nextMessages = <CustomerChatMessage>[...current.messages, message];
    _chats[idx] = current.copyWith(
      lastMessage: message.text,
      lastAtLabel: message.sentAtLabel,
      messages: nextMessages,
    );
    _emitChats();
    _emitMessages(chatId, nextMessages);
  }

  void _emitRequests() {
    if (!_requestsCtrl.isClosed) {
      _requestsCtrl.add(List<CustomerServiceRequest>.unmodifiable(_requests));
    }
  }

  void _emitChats() {
    if (!_chatsCtrl.isClosed) {
      _chatsCtrl.add(List<CustomerChatThread>.unmodifiable(_chats));
    }
  }

  void _emitMessages(String chatId, List<CustomerChatMessage> msgs) {
    final ctrl = _msgCtrls[chatId];
    if (ctrl != null && !ctrl.isClosed) {
      ctrl.add(List<CustomerChatMessage>.unmodifiable(msgs));
    }
  }

  @override
  void dispose() {
    _requestsCtrl.close();
    _chatsCtrl.close();
    for (final c in _msgCtrls.values) {
      c.close();
    }
    _msgCtrls.clear();
  }
}

import '../../service_provider/models/provider_models.dart';

/// SRS-aligned categories available for Customers to browse and filter
/// (strictly excluding Cooking / Baking / Recipe per SkillHer scope).
class CustomerSkillCategories {
  CustomerSkillCategories._();

  static const List<String> all = <String>[
    'Stitching',
    'Makeup',
    'Mehndi',
    'Graphic Design',
    'Tutoring',
    'Web Dev',
    'Freelancing',
  ];

  static const List<String> excludedKeywords = <String>[
    'cooking',
    'cook',
    'recipe',
    'recipes',
    'baking',
    'bake',
    'kitchen',
  ];

  static bool isAllowed(String value) {
    final normalized = value.trim().toLowerCase();
    for (final blocked in excludedKeywords) {
      if (normalized.contains(blocked)) return false;
    }
    return true;
  }
}

/// Signed-in Customer session identity (Male or Female). Guest mode when null.
class CustomerUserSession {
  const CustomerUserSession({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.genderLabel,
    this.city = 'Lahore',
  });

  final String userId;
  final String fullName;
  final String email;
  final String genderLabel; // Male | Female
  final String city;

  String get initials {
    final parts =
        fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'CU';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Woman Service Provider public profile visible to Guests and Customers.
class CustomerProviderProfile {
  const CustomerProviderProfile({
    required this.providerId,
    required this.fullName,
    required this.city,
    required this.bio,
    required this.rating,
    required this.reviewCount,
    required this.skills,
    required this.portfolio,
  });

  final String providerId;
  final String fullName;
  final String city;
  final String bio;
  final double rating;
  final int reviewCount;
  final List<String> skills;
  final List<PortfolioWorkItem> portfolio;

  String get initials {
    final parts =
        fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'SP';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Service catalog card displayed on Home, Services List, and Service Detail.
class CustomerServiceItem {
  const CustomerServiceItem({
    required this.serviceId,
    required this.title,
    required this.category,
    required this.description,
    required this.pricePkr,
    required this.deliveryTime,
    required this.deliveryMode,
    required this.city,
    required this.providerId,
    required this.providerName,
    required this.providerRating,
    required this.image,
    this.isFeatured = false,
    this.isPopular = false,
  });

  final String serviceId;
  final String title;
  final String category;
  final String description;
  final int pricePkr;
  final String deliveryTime;
  final String deliveryMode; // 'Online' | 'At Home'
  final String city;
  final String providerId;
  final String providerName;
  final double providerRating;
  final ProviderImageRef image;
  final bool isFeatured;
  final bool isPopular;
}

/// Customer booking request saved to Firestore `"serviceRequests"` after login.
class CustomerServiceRequest {
  const CustomerServiceRequest({
    required this.requestId,
    required this.customerId,
    required this.customerName,
    required this.providerId,
    required this.providerName,
    required this.serviceId,
    required this.serviceTitle,
    required this.message,
    required this.dateLabel,
    required this.budgetPkr,
    required this.status,
  });

  final String requestId;
  final String customerId;
  final String customerName;
  final String providerId;
  final String providerName;
  final String serviceId;
  final String serviceTitle;
  final String message;
  final String dateLabel;
  final int budgetPkr;
  final OrderLifecycleStatus status;

  CustomerServiceRequest copyWith({OrderLifecycleStatus? status}) {
    return CustomerServiceRequest(
      requestId: requestId,
      customerId: customerId,
      customerName: customerName,
      providerId: providerId,
      providerName: providerName,
      serviceId: serviceId,
      serviceTitle: serviceTitle,
      message: message,
      dateLabel: dateLabel,
      budgetPkr: budgetPkr,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toFirestore() => <String, dynamic>{
        'requestId': requestId,
        'customerId': customerId,
        'customerName': customerName,
        'providerId': providerId,
        'providerName': providerName,
        'serviceId': serviceId,
        'serviceTitle': serviceTitle,
        'customerMessage': message,
        'dateLabel': dateLabel,
        'budgetPkr': budgetPkr,
        'status': status.label,
      };
}

/// Chat message for Customer <-> Provider real-time messaging (`chats/{chatId}/messages`).
class CustomerChatMessage {
  const CustomerChatMessage({
    required this.messageId,
    required this.senderId,
    required this.isFromCustomer,
    required this.text,
    required this.sentAtLabel,
    this.isSystemNote = false,
  });

  final String messageId;
  final String senderId;
  final bool isFromCustomer;
  final String text;
  final String sentAtLabel;
  final bool isSystemNote;
}

/// Chat thread unlocked once a Provider accepts the Customer's request.
class CustomerChatThread {
  const CustomerChatThread({
    required this.chatId,
    required this.requestId,
    required this.customerId,
    required this.providerId,
    required this.providerName,
    required this.serviceTitle,
    required this.orderStatus,
    required this.lastMessage,
    required this.lastAtLabel,
    required this.messages,
  });

  final String chatId;
  final String requestId;
  final String customerId;
  final String providerId;
  final String providerName;
  final String serviceTitle;
  final OrderLifecycleStatus orderStatus;
  final String lastMessage;
  final String lastAtLabel;
  final List<CustomerChatMessage> messages;

  String get providerInitials {
    final parts = providerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'SP';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  CustomerChatThread copyWith({
    OrderLifecycleStatus? orderStatus,
    String? lastMessage,
    String? lastAtLabel,
    List<CustomerChatMessage>? messages,
  }) {
    return CustomerChatThread(
      chatId: chatId,
      requestId: requestId,
      customerId: customerId,
      providerId: providerId,
      providerName: providerName,
      serviceTitle: serviceTitle,
      orderStatus: orderStatus ?? this.orderStatus,
      lastMessage: lastMessage ?? this.lastMessage,
      lastAtLabel: lastAtLabel ?? this.lastAtLabel,
      messages: messages ?? this.messages,
    );
  }
}

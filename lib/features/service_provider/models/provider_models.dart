import 'package:flutter/material.dart';

/// Allowed women skill categories in SkillHer (strictly excluding Cooking/Baking).
class ProviderSkillCategories {
  ProviderSkillCategories._();

  static const List<String> all = <String>[
    'Stitching & Tailoring',
    'Makeup & Beauty',
    'Graphic Design',
    'Content Writing',
    'Digital Marketing',
    'Web Development',
    'Freelancing Skills',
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

  static bool isAllowedText(String input) {
    final normalized = input.trim().toLowerCase();
    for (final keyword in excludedKeywords) {
      if (normalized.contains(keyword)) return false;
    }
    return true;
  }
}

/// Exact order lifecycle requested for SkillHer Service Providers:
/// `Pending -> Accepted -> In Progress -> Delivered -> Completed` (or `Declined`).
enum OrderLifecycleStatus {
  pending('Pending'),
  accepted('Accepted'),
  inProgress('In Progress'),
  delivered('Delivered'),
  completed('Completed'),
  declined('Declined');

  const OrderLifecycleStatus(this.label);

  final String label;

  /// Linear progression order used by the status stepper (0..4, or -1 if declined).
  int get stepIndex => switch (this) {
        OrderLifecycleStatus.pending => 0,
        OrderLifecycleStatus.accepted => 1,
        OrderLifecycleStatus.inProgress => 2,
        OrderLifecycleStatus.delivered => 3,
        OrderLifecycleStatus.completed => 4,
        OrderLifecycleStatus.declined => -1,
      };

  bool get isActiveOrder =>
      this == OrderLifecycleStatus.accepted ||
      this == OrderLifecycleStatus.inProgress ||
      this == OrderLifecycleStatus.delivered;

  bool canTransitionTo(OrderLifecycleStatus next) {
    return switch (this) {
      OrderLifecycleStatus.pending =>
        next == OrderLifecycleStatus.accepted ||
            next == OrderLifecycleStatus.declined,
      OrderLifecycleStatus.accepted => next == OrderLifecycleStatus.inProgress,
      OrderLifecycleStatus.inProgress => next == OrderLifecycleStatus.delivered,
      OrderLifecycleStatus.delivered => next == OrderLifecycleStatus.completed,
      OrderLifecycleStatus.completed || OrderLifecycleStatus.declined => false,
    };
  }

  static OrderLifecycleStatus fromLabel(String value) {
    return OrderLifecycleStatus.values.firstWhere(
      (s) => s.label.toLowerCase() == value.trim().toLowerCase(),
      orElse: () => OrderLifecycleStatus.pending,
    );
  }
}

/// Firebase Storage image metadata supporting both live download URLs and
/// offline sample art previews when Firebase is not yet attached.
class ProviderImageRef {
  const ProviderImageRef({
    required this.storagePath,
    required this.label,
    required this.colorValue,
    required this.iconCodePoint,
    this.imageUrl,
  });

  final String storagePath;
  final String label;
  final int colorValue;
  final int iconCodePoint;
  final String? imageUrl;

  Color get color => Color(colorValue);

  Map<String, dynamic> toMap() => <String, dynamic>{
        'storagePath': storagePath,
        'label': label,
        'colorValue': colorValue,
        'iconCodePoint': iconCodePoint,
        'imageUrl': imageUrl,
      };

  factory ProviderImageRef.fromMap(Map<String, dynamic> map) {
    return ProviderImageRef(
      storagePath: map['storagePath'] as String? ?? '',
      label: map['label'] as String? ?? 'Sample Work',
      colorValue: map['colorValue'] as int? ?? 0xFFBE185D,
      iconCodePoint: map['iconCodePoint'] as int? ?? 0xe4f3,
      imageUrl: map['imageUrl'] as String?,
    );
  }
}

/// Portfolio work item stored under the provider document or subcollection.
class PortfolioWorkItem {
  const PortfolioWorkItem({
    required this.id,
    required this.providerId,
    required this.title,
    required this.description,
    required this.category,
    required this.image,
    required this.createdAtLabel,
  });

  final String id;
  final String providerId;
  final String title;
  final String description;
  final String category;
  final ProviderImageRef image;
  final String createdAtLabel;

  Map<String, dynamic> toFirestore() => <String, dynamic>{
        'id': id,
        'providerId': providerId,
        'title': title,
        'description': description,
        'category': category,
        'image': image.toMap(),
        'createdAtLabel': createdAtLabel,
      };

  factory PortfolioWorkItem.fromFirestore(Map<String, dynamic> data) {
    return PortfolioWorkItem(
      id: data['id'] as String? ?? '',
      providerId: data['providerId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'Stitching & Tailoring',
      image: ProviderImageRef.fromMap(
        (data['image'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      ),
      createdAtLabel: data['createdAtLabel'] as String? ?? 'Today',
    );
  }
}

/// Service Provider profile mapped to Firestore collection `"serviceProviders"`.
class ProviderProfile {
  const ProviderProfile({
    required this.providerId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.city,
    required this.bio,
    required this.isWoman,
    required this.rating,
    required this.ratingCount,
    required this.skills,
    required this.portfolio,
    this.profileImage,
  });

  final String providerId;
  final String fullName;
  final String email;
  final String phone;
  final String city;
  final String bio;
  final bool isWoman;
  final double rating;
  final int ratingCount;
  final List<String> skills;
  final List<PortfolioWorkItem> portfolio;
  final ProviderImageRef? profileImage;

  String get initials {
    final parts =
        fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'SP';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Dynamic profile completion score (0–100%).
  int get completionPercentage {
    var score = 0;
    if (fullName.trim().length >= 2) score += 15;
    if (profileImage != null) score += 15;
    if (city.trim().length >= 2) score += 10;
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length >= 10) score += 15;
    if (bio.trim().length >= 10) score += 15;
    if (skills.isNotEmpty) score += 15;
    if (portfolio.isNotEmpty) score += 15;
    return score.clamp(0, 100);
  }

  ProviderProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? city,
    String? bio,
    bool? isWoman,
    double? rating,
    int? ratingCount,
    List<String>? skills,
    List<PortfolioWorkItem>? portfolio,
    ProviderImageRef? profileImage,
    bool clearProfileImage = false,
  }) {
    return ProviderProfile(
      providerId: providerId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      isWoman: isWoman ?? this.isWoman,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      skills: skills ?? this.skills,
      portfolio: portfolio ?? this.portfolio,
      profileImage:
          clearProfileImage ? null : (profileImage ?? this.profileImage),
    );
  }

  Map<String, dynamic> toFirestore() => <String, dynamic>{
        'providerId': providerId,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'city': city,
        'bio': bio,
        'gender': isWoman ? 'female' : 'male',
        'rating': rating,
        'ratingCount': ratingCount,
        'skills': skills,
        'profileImage': profileImage?.toMap(),
        'portfolio': portfolio.map((p) => p.toFirestore()).toList(),
        'completionPercentage': completionPercentage,
      };

  factory ProviderProfile.fromFirestore(Map<String, dynamic> data) {
    final rawPortfolio = data['portfolio'] as List<dynamic>? ?? const [];
    return ProviderProfile(
      providerId: data['providerId'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      city: data['city'] as String? ?? '',
      bio: data['bio'] as String? ?? '',
      isWoman: (data['gender'] as String? ?? 'female') == 'female',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      skills: List<String>.from(data['skills'] as List<dynamic>? ?? const []),
      portfolio: rawPortfolio
          .map(
            (e) => PortfolioWorkItem.fromFirestore(e as Map<String, dynamic>),
          )
          .toList(),
      profileImage: data['profileImage'] != null
          ? ProviderImageRef.fromMap(
              data['profileImage'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

/// Service document mapped to Firestore collection `"services"` with `providerId`.
class ProviderServiceModel {
  const ProviderServiceModel({
    required this.serviceId,
    required this.providerId,
    required this.title,
    required this.category,
    required this.description,
    required this.pricePkr,
    required this.deliveryTime,
    required this.image,
    required this.isActive,
    required this.createdAtLabel,
  });

  final String serviceId;
  final String providerId;
  final String title;
  final String category;
  final String description;
  final int pricePkr;
  final String deliveryTime;
  final ProviderImageRef image;
  final bool isActive;
  final String createdAtLabel;

  String get statusLabel => isActive ? 'Active' : 'Paused';

  ProviderServiceModel copyWith({
    String? title,
    String? category,
    String? description,
    int? pricePkr,
    String? deliveryTime,
    ProviderImageRef? image,
    bool? isActive,
  }) {
    return ProviderServiceModel(
      serviceId: serviceId,
      providerId: providerId,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      pricePkr: pricePkr ?? this.pricePkr,
      deliveryTime: deliveryTime ?? this.deliveryTime,
      image: image ?? this.image,
      isActive: isActive ?? this.isActive,
      createdAtLabel: createdAtLabel,
    );
  }

  Map<String, dynamic> toFirestore() => <String, dynamic>{
        'serviceId': serviceId,
        'providerId': providerId,
        'title': title,
        'category': category,
        'description': description,
        'pricePkr': pricePkr,
        'deliveryTime': deliveryTime,
        'image': image.toMap(),
        'isActive': isActive,
        'status': statusLabel,
        'createdAtLabel': createdAtLabel,
      };
}

/// Customer request mapped to Firestore collection `"serviceRequests"` with `status`.
class ServiceRequestOrder {
  const ServiceRequestOrder({
    required this.requestId,
    required this.providerId,
    required this.customerId,
    required this.customerName,
    required this.customerMessage,
    required this.serviceId,
    required this.serviceTitle,
    required this.dateLabel,
    required this.budgetPkr,
    required this.status,
  });

  final String requestId;
  final String providerId;
  final String customerId;
  final String customerName;
  final String customerMessage;
  final String serviceId;
  final String serviceTitle;
  final String dateLabel;
  final int budgetPkr;
  final OrderLifecycleStatus status;

  String get customerInitials {
    final parts = customerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CU';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  ServiceRequestOrder copyWith({
    OrderLifecycleStatus? status,
  }) {
    return ServiceRequestOrder(
      requestId: requestId,
      providerId: providerId,
      customerId: customerId,
      customerName: customerName,
      customerMessage: customerMessage,
      serviceId: serviceId,
      serviceTitle: serviceTitle,
      dateLabel: dateLabel,
      budgetPkr: budgetPkr,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toFirestore() => <String, dynamic>{
        'requestId': requestId,
        'providerId': providerId,
        'customerId': customerId,
        'customerName': customerName,
        'customerMessage': customerMessage,
        'serviceId': serviceId,
        'serviceTitle': serviceTitle,
        'dateLabel': dateLabel,
        'budgetPkr': budgetPkr,
        'status': status.label,
      };
}

/// Real-time message stored inside Firestore `"chats/{chatId}/messages"`.
class ProviderChatMessage {
  const ProviderChatMessage({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.isFromProvider,
    required this.text,
    required this.sentAtLabel,
    this.isSystemNote = false,
  });

  final String messageId;
  final String senderId;
  final String senderName;
  final bool isFromProvider;
  final String text;
  final String sentAtLabel;
  final bool isSystemNote;

  Map<String, dynamic> toFirestore() => <String, dynamic>{
        'messageId': messageId,
        'senderId': senderId,
        'senderName': senderName,
        'isFromProvider': isFromProvider,
        'text': text,
        'sentAtLabel': sentAtLabel,
        'isSystemNote': isSystemNote,
      };
}

/// Chat thread stored inside Firestore collection `"chats"`.
class ProviderChatThread {
  const ProviderChatThread({
    required this.chatId,
    required this.requestId,
    required this.providerId,
    required this.customerId,
    required this.customerName,
    required this.serviceTitle,
    required this.orderStatus,
    required this.lastMessage,
    required this.lastAtLabel,
    required this.unreadCount,
    required this.messages,
  });

  final String chatId;
  final String requestId;
  final String providerId;
  final String customerId;
  final String customerName;
  final String serviceTitle;
  final OrderLifecycleStatus orderStatus;
  final String lastMessage;
  final String lastAtLabel;
  final int unreadCount;
  final List<ProviderChatMessage> messages;

  String get customerInitials {
    final parts = customerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CU';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  ProviderChatThread copyWith({
    OrderLifecycleStatus? orderStatus,
    String? lastMessage,
    String? lastAtLabel,
    int? unreadCount,
    List<ProviderChatMessage>? messages,
  }) {
    return ProviderChatThread(
      chatId: chatId,
      requestId: requestId,
      providerId: providerId,
      customerId: customerId,
      customerName: customerName,
      serviceTitle: serviceTitle,
      orderStatus: orderStatus ?? this.orderStatus,
      lastMessage: lastMessage ?? this.lastMessage,
      lastAtLabel: lastAtLabel ?? this.lastAtLabel,
      unreadCount: unreadCount ?? this.unreadCount,
      messages: messages ?? this.messages,
    );
  }
}

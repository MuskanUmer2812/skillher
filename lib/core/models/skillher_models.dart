import 'package:flutter/material.dart';

import '../../features/home/models/home_models.dart';

/// Supported user gender values in SkillHer (`users/{uid}.gender`, Page 8).
enum UserGender {
  female('female', 'Female'),
  male('male', 'Male');

  const UserGender(this.id, this.label);

  final String id;
  final String label;
}

/// Lifecycle states for a listing (`services/{id}` & `tutorials/{id}`, Page 8).
enum ListingStatus {
  pendingReview('pending_review', 'Pending Review'),
  active('active', 'Active'),
  rejected('rejected', 'Rejected');

  const ListingStatus(this.id, this.label);

  final String id;
  final String label;
}

/// Request state machine from SkillHer SRS Page 9 & 10 (Flowchart 1B).
enum RequestStatus {
  pending('pending', 'PENDING'),
  accepted('accepted', 'ACCEPTED'),
  rejected('rejected', 'REJECTED'),
  inProgress('in_progress', 'IN PROGRESS'),
  completed('completed', 'DONE'),
  cancelled('cancelled', 'CANCELLED');

  const RequestStatus(this.id, this.label);

  final String id;
  final String label;

  /// Enforces valid SRS status transitions (Page 10 State Machine).
  bool canTransitionTo(RequestStatus next) {
    return switch (this) {
      RequestStatus.pending =>
        next == RequestStatus.accepted ||
            next == RequestStatus.rejected ||
            next == RequestStatus.cancelled,
      RequestStatus.accepted =>
        next == RequestStatus.inProgress ||
            next == RequestStatus.completed ||
            next == RequestStatus.cancelled,
      RequestStatus.inProgress =>
        next == RequestStatus.completed || next == RequestStatus.cancelled,
      RequestStatus.rejected ||
      RequestStatus.completed ||
      RequestStatus.cancelled =>
        false,
    };
  }
}

/// User profile document aligned with Cloud Firestore `users/{userId}` (Page 8).
class SkillHerUser {
  const SkillHerUser({
    required this.userId,
    required this.fullName,
    required this.email,
    this.phone,
    this.age,
    required this.gender,
    required this.roles,
    required this.skills,
    required this.bio,
    required this.city,
    this.isVerified = false,
    this.isActive = true,
    this.ratingAvg = 0.0,
    this.ratingCount = 0,
    this.fcmToken,
    this.learnersCount = 0,
  });

  final String userId;
  final String fullName;
  final String email;
  final String? phone;
  final int? age;
  final UserGender gender;
  final List<SkillHerRole> roles;
  final List<String> skills;
  final String bio;
  final String city;
  final bool isVerified;
  final bool isActive;
  final double ratingAvg;
  final int ratingCount;
  final String? fcmToken;
  final int learnersCount;

  /// Extracts initials for circular avatar placeholders (e.g., "AY", "SK").
  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'SH';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// First name used in greetings.
  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  bool get isAdmin => roles.contains(SkillHerRole.admin);
  bool get isWomanProvider =>
      gender == UserGender.female && roles.contains(SkillHerRole.provider);
  bool get isTeacher => roles.contains(SkillHerRole.teacher);
  bool get isClientPortalUser =>
      roles.contains(SkillHerRole.customer) &&
      !isWomanProvider &&
      !isTeacher &&
      !isAdmin;

  SkillHerUser copyWith({
    String? fullName,
    String? phone,
    int? age,
    List<SkillHerRole>? roles,
    List<String>? skills,
    String? bio,
    String? city,
    bool? isVerified,
    bool? isActive,
    double? ratingAvg,
    int? ratingCount,
    String? fcmToken,
  }) {
    return SkillHerUser(
      userId: userId,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      gender: gender,
      roles: roles ?? this.roles,
      skills: skills ?? this.skills,
      bio: bio ?? this.bio,
      city: city ?? this.city,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      ratingCount: ratingCount ?? this.ratingCount,
      fcmToken: fcmToken ?? this.fcmToken,
      learnersCount: learnersCount,
    );
  }
}

/// Portfolio work sample (`users/{userId}/portfolio/{portfolioId}`, Page 8).
class PortfolioItem {
  const PortfolioItem({
    required this.portfolioId,
    required this.userId,
    required this.categoryId,
    required this.categoryLabel,
    required this.title,
    required this.description,
    required this.mediaType,
    required this.tagLabel,
  });

  final String portfolioId;
  final String userId;
  final String categoryId;
  final String categoryLabel;
  final String title;
  final String description;
  final String mediaType; // image | pdf | video
  final String tagLabel;
}

/// Full service listing aligned with Firestore `services/{serviceId}` (Pages 8 & 10).
class ServiceListing {
  const ServiceListing({
    required this.serviceId,
    required this.providerId,
    required this.providerName,
    required this.categoryId,
    required this.categoryLabel,
    required this.title,
    required this.description,
    required this.priceMinPkr,
    required this.priceMaxPkr,
    required this.pricingUnit,
    required this.deliveryMode,
    required this.ratingAvg,
    required this.orderCount,
    required this.status,
    required this.isActive,
    required this.previewTag,
    required this.icon,
    this.isProviderVerified = true,
    this.galleryLabels = const <String>[
      'Cover Sample',
      'Detail Close-up',
      'Finished Work',
      'Packaging & Delivery',
    ],
  });

  final String serviceId;
  final String providerId;
  final String providerName;
  final String categoryId;
  final String categoryLabel;
  final String title;
  final String description;
  final int priceMinPkr;
  final int priceMaxPkr;
  final String pricingUnit;
  final String deliveryMode;
  final double ratingAvg;
  final int orderCount;
  final ListingStatus status;
  final bool isActive;
  final String previewTag;
  final IconData icon;
  final bool isProviderVerified;
  final List<String> galleryLabels;

  ServiceListing copyWith({
    ListingStatus? status,
    bool? isActive,
    double? ratingAvg,
    int? orderCount,
  }) {
    return ServiceListing(
      serviceId: serviceId,
      providerId: providerId,
      providerName: providerName,
      categoryId: categoryId,
      categoryLabel: categoryLabel,
      title: title,
      description: description,
      priceMinPkr: priceMinPkr,
      priceMaxPkr: priceMaxPkr,
      pricingUnit: pricingUnit,
      deliveryMode: deliveryMode,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      orderCount: orderCount ?? this.orderCount,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      previewTag: previewTag,
      icon: icon,
      isProviderVerified: isProviderVerified,
      galleryLabels: galleryLabels,
    );
  }

  /// Converts to lightweight [ServiceSummary] for WF-04 Home cards.
  ServiceSummary toSummary() {
    return ServiceSummary(
      id: serviceId,
      title: title,
      providerName: providerName,
      categoryId: categoryId,
      categoryLabel: categoryLabel,
      priceMinPkr: priceMinPkr,
      pricingUnit: pricingUnit,
      deliveryMode: deliveryMode,
      ratingAvg: ratingAvg,
      previewTag: previewTag,
      icon: icon,
    );
  }
}

/// Full tutorial document aligned with Firestore `tutorials/{tutorialId}` (Pages 8 & 10).
class TutorialItem {
  const TutorialItem({
    required this.tutorialId,
    required this.teacherId,
    required this.teacherName,
    required this.categoryId,
    required this.categoryLabel,
    required this.title,
    required this.description,
    required this.level,
    required this.resourceType,
    required this.durationLabel,
    required this.tags,
    required this.status,
    required this.viewsCount,
  });

  final String tutorialId;
  final String teacherId;
  final String teacherName;
  final String categoryId;
  final String categoryLabel;
  final String title;
  final String description;
  final String level;
  final String resourceType; // Video | PDF | Live Note
  final String durationLabel;
  final List<String> tags;
  final ListingStatus status;
  final int viewsCount;

  TutorialItem copyWith({
    ListingStatus? status,
    int? viewsCount,
  }) {
    return TutorialItem(
      tutorialId: tutorialId,
      teacherId: teacherId,
      teacherName: teacherName,
      categoryId: categoryId,
      categoryLabel: categoryLabel,
      title: title,
      description: description,
      level: level,
      resourceType: resourceType,
      durationLabel: durationLabel,
      tags: tags,
      status: status ?? this.status,
      viewsCount: viewsCount ?? this.viewsCount,
    );
  }

  /// Converts to lightweight [TutorialSummary] for WF-04 Home cards.
  TutorialSummary toSummary() {
    return TutorialSummary(
      id: tutorialId,
      title: title,
      teacherName: teacherName,
      categoryId: categoryId,
      categoryLabel: categoryLabel,
      durationLabel: durationLabel,
      resourceType: resourceType,
      level: level,
    );
  }
}

/// Service booking request (`service_requests/{requestId}`, Pages 9 & 10).
class ServiceRequest {
  const ServiceRequest({
    required this.requestId,
    required this.serviceId,
    required this.serviceTitle,
    required this.customerId,
    required this.customerName,
    required this.providerId,
    required this.providerName,
    required this.categoryId,
    required this.requestNote,
    required this.preferredDate,
    required this.deliveryMode,
    required this.status,
    this.quotedPricePkr,
    this.reason,
    this.paymentNote,
    this.rating,
    this.reviewComment,
  });

  final String requestId;
  final String serviceId;
  final String serviceTitle;
  final String customerId;
  final String customerName;
  final String providerId;
  final String providerName;
  final String categoryId;
  final String requestNote;
  final String preferredDate;
  final String deliveryMode;
  final RequestStatus status;
  final int? quotedPricePkr;
  final String? reason;
  final String? paymentNote; // Optional Phase 2 UC-12
  final int? rating; // Optional Phase 2 UC-12 (1..5 stars)
  final String? reviewComment;

  ServiceRequest copyWith({
    RequestStatus? status,
    int? quotedPricePkr,
    String? reason,
    String? paymentNote,
    int? rating,
    String? reviewComment,
  }) {
    return ServiceRequest(
      requestId: requestId,
      serviceId: serviceId,
      serviceTitle: serviceTitle,
      customerId: customerId,
      customerName: customerName,
      providerId: providerId,
      providerName: providerName,
      categoryId: categoryId,
      requestNote: requestNote,
      preferredDate: preferredDate,
      deliveryMode: deliveryMode,
      status: status ?? this.status,
      quotedPricePkr: quotedPricePkr ?? this.quotedPricePkr,
      reason: reason ?? this.reason,
      paymentNote: paymentNote ?? this.paymentNote,
      rating: rating ?? this.rating,
      reviewComment: reviewComment ?? this.reviewComment,
    );
  }
}

/// Real-time chat message (`conversations/{id}/messages/{messageId}`, Page 9).
class ChatMessage {
  const ChatMessage({
    required this.messageId,
    required this.senderId,
    required this.text,
    required this.sentAtLabel,
    this.attachmentLabel,
    this.isRead = true,
  });

  final String messageId;
  final String senderId;
  final String text;
  final String sentAtLabel;
  final String? attachmentLabel;
  final bool isRead;
}

/// Conversation thread (`conversations/{conversationId}`, Page 9).
class ChatConversation {
  const ChatConversation({
    required this.conversationId,
    required this.participantIds,
    required this.peerId,
    required this.peerName,
    required this.isPeerOnline,
    required this.contextType,
    required this.contextId,
    required this.contextTitle,
    required this.contextStatus,
    required this.lastMessage,
    required this.lastAtLabel,
    required this.unreadCount,
    required this.messages,
  });

  final String conversationId;
  final List<String> participantIds;
  final String peerId;
  final String peerName;
  final bool isPeerOnline;
  final String contextType; // request | tutorial | general
  final String contextId;
  final String contextTitle;
  final String contextStatus;
  final String lastMessage;
  final String lastAtLabel;
  final int unreadCount;
  final List<ChatMessage> messages;

  String get peerInitials {
    final parts = peerName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  ChatConversation copyWith({
    String? lastMessage,
    String? lastAtLabel,
    int? unreadCount,
    List<ChatMessage>? messages,
  }) {
    return ChatConversation(
      conversationId: conversationId,
      participantIds: participantIds,
      peerId: peerId,
      peerName: peerName,
      isPeerOnline: isPeerOnline,
      contextType: contextType,
      contextId: contextId,
      contextTitle: contextTitle,
      contextStatus: contextStatus,
      lastMessage: lastMessage ?? this.lastMessage,
      lastAtLabel: lastAtLabel ?? this.lastAtLabel,
      unreadCount: unreadCount ?? this.unreadCount,
      messages: messages ?? this.messages,
    );
  }
}

/// Notification record (`notifications/{notificationId}`, Page 9).
class AppNotification {
  const AppNotification({
    required this.notificationId,
    required this.recipientId,
    required this.type,
    required this.title,
    required this.body,
    required this.refType,
    required this.refId,
    required this.isRead,
    required this.isToday,
    required this.timeLabel,
  });

  final String notificationId;
  final String recipientId;
  final String type; // request | chat | tutorial | admin
  final String title;
  final String body;
  final String refType;
  final String refId;
  final bool isRead;
  final bool isToday;
  final String timeLabel;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      notificationId: notificationId,
      recipientId: recipientId,
      type: type,
      title: title,
      body: body,
      refType: refType,
      refId: refId,
      isRead: isRead ?? this.isRead,
      isToday: isToday,
      timeLabel: timeLabel,
    );
  }
}

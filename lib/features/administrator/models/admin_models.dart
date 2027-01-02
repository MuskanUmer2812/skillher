import '../../../core/models/skillher_models.dart';

/// Rules enforcing SkillHer's exact 7 approved categories and strict
/// exclusion of Cooking & Baking.
class AdminCategoryRules {
  AdminCategoryRules._();

  static const List<String> approvedNames = <String>[
    'Stitching',
    'Makeup',
    'Mehndi',
    'Graphic Design',
    'Tutoring',
    'Web Dev',
    'Freelancing',
  ];

  static const List<String> _blockedKeywords = <String>[
    'cooking',
    'cook',
    'baking',
    'bake',
    'recipe',
    'recipes',
    'kitchen',
  ];

  static bool isBlockedName(String input) {
    final normalized = input.trim().toLowerCase();
    for (final keyword in _blockedKeywords) {
      if (normalized.contains(keyword)) return true;
    }
    return false;
  }
}

/// Admin category configuration item synced with offline platform state.
class AdminCategoryItem {
  const AdminCategoryItem({
    required this.id,
    required this.stateCategoryId,
    required this.name,
    required this.isEnabled,
  });

  final String id;
  final String stateCategoryId;
  final String name;
  final bool isEnabled;

  AdminCategoryItem copyWith({bool? isEnabled}) {
    return AdminCategoryItem(
      id: id,
      stateCategoryId: stateCategoryId,
      name: name,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}

/// Role filter chips for Screen 2: Manage Users & Roles.
enum AdminUserRoleFilter {
  all('All'),
  womanProvider('Woman Provider'),
  workingWomen('Working Women'),
  customer('Customer');

  const AdminUserRoleFilter(this.label);

  final String label;
}

/// Combined view combining a customer booking (`service_requests`) with the
/// customer's profile details so Admin can inspect customers taking services.
class CustomerBookingDetail {
  const CustomerBookingDetail({
    required this.request,
    required this.customerCity,
    required this.customerGenderLabel,
    required this.customerEmail,
    this.customerPhone,
  });

  final ServiceRequest request;
  final String customerCity;
  final String customerGenderLabel;
  final String customerEmail;
  final String? customerPhone;
}

/// Snapshot of Platform KPIs & Queue counters displayed on Admin Dashboard.
class AdminDashboardKpis {
  const AdminDashboardKpis({
    required this.totalUsers,
    required this.womenProviders,
    required this.customers,
    required this.workingWomen,
    required this.totalServices,
    required this.totalTutorials,
    required this.pendingRequests,
    required this.completedOrders,
    required this.pendingVerifications,
    required this.pendingListings,
    required this.pendingTutorials,
    required this.openRequests,
    required this.totalCustomerBookings,
  });

  final int totalUsers;
  final int womenProviders;
  final int customers;
  final int workingWomen;
  final int totalServices;
  final int totalTutorials;
  final int pendingRequests;
  final int completedOrders;
  final int pendingVerifications;
  final int pendingListings;
  final int pendingTutorials;
  final int openRequests;
  final int totalCustomerBookings;
}

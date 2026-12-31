import 'package:flutter/material.dart';

import '../../service_provider/widgets/provider_common_widgets.dart';
import '../../service_provider/widgets/provider_theme.dart';
import '../models/customer_models.dart';

/// Compact service card shared across Customer Home and Services Filter list,
/// inheriting the exact single-color Executive Indigo (`#3730A3`) styling.
class CustomerServiceCard extends StatelessWidget {
  const CustomerServiceCard({
    super.key,
    required this.service,
    required this.onTap,
    this.compactHorizontal = false,
  });

  final CustomerServiceItem service;
  final VoidCallback onTap;
  final bool compactHorizontal;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: compactHorizontal ? 210 : null,
        padding: const EdgeInsets.all(12),
        decoration: ProviderTheme.cardDecoration(radius: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProviderImageThumbnail(
              image: service.image,
              height: compactHorizontal ? 96 : 112,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: ProviderTheme.primaryTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    service.category,
                    style: const TextStyle(
                      color: ProviderTheme.primary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    service.deliveryMode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: ProviderTheme.muted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              service.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ProviderTheme.ink,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${service.providerName} • ${service.city}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ProviderTheme.muted,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PKR ${service.pricePkr}',
                  style: const TextStyle(
                    color: ProviderTheme.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: ProviderTheme.primary,
                      size: 14,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      service.providerRating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: ProviderTheme.ink,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void showCustomerSnackBar(
  BuildContext context, {
  required String message,
  bool isError = false,
}) {
  showProviderSnackBar(context, message: message, isError: isError);
}

import 'package:flutter/material.dart';

import '../../../core/models/skillher_models.dart';
import '../services/admin_controller.dart';
import '../widgets/admin_theme.dart';

/// 4. Moderate Content screen (`UC-10`, `Flowchart 1C`, `WF-14`).
/// Moderates pending service listings AND pending tutorials, plus displays full
/// customer booking details & request oversight controls.
class AdminModerateScreen extends StatelessWidget {
  const AdminModerateScreen({
    super.key,
    required this.controller,
    required this.onBackToCategories,
    required this.onBackToAdminHome,
    this.onBackToLogin,
  });

  final AdminController controller;
  final VoidCallback onBackToCategories;
  final VoidCallback onBackToAdminHome;
  final VoidCallback? onBackToLogin;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (!controller.isAdminAuthorized) {
          return AdminAccessBlockedView(onBackToLogin: onBackToLogin);
        }

        final pendingServices = controller.pendingListings;
        final pendingTutorials = controller.pendingTutorials;
        final approvedCount = controller.approvedCustomerServices.length;
        final rejectedCount = controller.rejectedListings.length;
        final customerBookings = controller.customerBookings;

        return AdminResponsiveBody(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  children: [
                    // ── Header Summary Card ──────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: AdminTheme.cardDecoration(radius: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Moderate Content',
                            style: TextStyle(
                              color: AdminTheme.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Review pending services & tutorials. Approved listings become visible to customers and learners; rejected items stay hidden.',
                            style: TextStyle(
                              color: AdminTheme.muted,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              AdminStatusPill(
                                label: '${pendingServices.length} Services Waiting',
                              ),
                              AdminStatusPill(
                                label: '${pendingTutorials.length} Tutorials Waiting',
                              ),
                              AdminStatusPill(
                                label: '$approvedCount Visible Services',
                              ),
                              AdminStatusPill(
                                label: '$rejectedCount Hidden / Rejected',
                                isDestructive: rejectedCount > 0,
                                isNeutral: rejectedCount == 0,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Pending Service Listings ─────────────────────────
                    const Text(
                      'Service Listings Waiting for Review',
                      style: TextStyle(
                        color: AdminTheme.ink,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (pendingServices.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: AdminTheme.cardDecoration(radius: 18),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              size: 32,
                              color: AdminTheme.primary,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Moderation queue is clear',
                              style: TextStyle(
                                color: AdminTheme.ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'All submitted service listings have been reviewed.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AdminTheme.muted,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...pendingServices.map((listing) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: AdminTheme.cardDecoration(radius: 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      listing.title,
                                      style: const TextStyle(
                                        color: AdminTheme.ink,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  AdminStatusPill(
                                    label: listing.categoryLabel,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Provider: ${listing.providerName}',
                                style: const TextStyle(
                                  color: AdminTheme.muted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Price: PKR ${listing.priceMinPkr} – ${listing.priceMaxPkr} (${listing.pricingUnit})',
                                style: const TextStyle(
                                  color: AdminTheme.primary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                listing.description,
                                style: const TextStyle(
                                  color: AdminTheme.ink,
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () {
                                      final msg =
                                          controller.approveListing(listing);
                                      showAdminSnackBar(
                                        context,
                                        message: msg,
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AdminTheme.primary,
                                      minimumSize: const Size(0, 40),
                                    ),
                                    icon: const Icon(
                                      Icons.check_rounded,
                                      size: 17,
                                    ),
                                    label: const Text('Approve'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      final msg =
                                          controller.rejectListing(listing);
                                      showAdminSnackBar(
                                        context,
                                        message: msg,
                                        isError: true,
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AdminTheme.crimson,
                                      side: const BorderSide(
                                        color: AdminTheme.crimson,
                                      ),
                                      minimumSize: const Size(0, 40),
                                    ),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 17,
                                    ),
                                    label: const Text('Reject'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                    const SizedBox(height: 18),

                    // ── Pending Tutorials Queue (SRS UC-05 / WF-14) ──────
                    const Text(
                      'Tutorials Waiting for Review',
                      style: TextStyle(
                        color: AdminTheme.ink,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (pendingTutorials.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: AdminTheme.cardDecoration(radius: 16),
                        child: const Text(
                          'All submitted tutorials have been reviewed.',
                          style: TextStyle(
                            color: AdminTheme.muted,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      ...pendingTutorials.map((tut) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: AdminTheme.cardDecoration(radius: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      tut.title,
                                      style: const TextStyle(
                                        color: AdminTheme.ink,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  AdminStatusPill(label: tut.categoryLabel),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Teacher: ${tut.teacherName} • ${tut.resourceType} • ${tut.durationLabel} • ${tut.level}',
                                style: const TextStyle(
                                  color: AdminTheme.muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                tut.description,
                                style: const TextStyle(
                                  color: AdminTheme.ink,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  FilledButton(
                                    onPressed: () {
                                      final msg =
                                          controller.approveTutorial(tut);
                                      showAdminSnackBar(
                                        context,
                                        message: msg,
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AdminTheme.primary,
                                      minimumSize: const Size(0, 38),
                                    ),
                                    child: const Text('Approve Tutorial'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () {
                                      final msg =
                                          controller.rejectTutorial(tut);
                                      showAdminSnackBar(
                                        context,
                                        message: msg,
                                        isError: true,
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AdminTheme.crimson,
                                      side: const BorderSide(
                                        color: AdminTheme.crimson,
                                      ),
                                      minimumSize: const Size(0, 38),
                                    ),
                                    child: const Text('Reject Tutorial'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                    const SizedBox(height: 18),

                    // ── Customer Bookings & Open Requests Oversight ───────
                    const Text(
                      'Customer Service Bookings & Open Requests',
                      style: TextStyle(
                        color: AdminTheme.ink,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (customerBookings.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: AdminTheme.cardDecoration(radius: 16),
                        child: const Text(
                          'No customer service bookings yet.',
                          style: TextStyle(
                            color: AdminTheme.muted,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      ...customerBookings.map((detail) {
                        final req = detail.request;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: AdminTheme.cardDecoration(radius: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${req.customerName} (${detail.customerGenderLabel}, ${detail.customerCity})',
                                          style: const TextStyle(
                                            color: AdminTheme.ink,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${req.serviceTitle} • Freelancer: ${req.providerName}',
                                          style: const TextStyle(
                                            color: AdminTheme.primary,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                        Text(
                                          'Date: ${req.preferredDate} • ${req.deliveryMode} • ${detail.customerEmail}',
                                          style: const TextStyle(
                                            color: AdminTheme.muted,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  AdminStatusPill(
                                    label: req.status.label,
                                    isDestructive:
                                        req.status == RequestStatus.rejected ||
                                            req.status ==
                                                RequestStatus.cancelled,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                req.requestNote,
                                style: const TextStyle(
                                  color: AdminTheme.ink,
                                  fontSize: 12.5,
                                ),
                              ),
                              if (req.status.canTransitionTo(
                                    RequestStatus.cancelled,
                                  ) ||
                                  req.status.canTransitionTo(
                                    RequestStatus.accepted,
                                  ) ||
                                  req.status.canTransitionTo(
                                    RequestStatus.completed,
                                  )) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    if (req.status
                                        .canTransitionTo(RequestStatus.accepted))
                                      OutlinedButton(
                                        onPressed: () {
                                          final msg =
                                              controller.updateRequestStatus(
                                            req.requestId,
                                            RequestStatus.accepted,
                                          );
                                          showAdminSnackBar(
                                            context,
                                            message: msg,
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(0, 34),
                                        ),
                                        child: const Text('Accept'),
                                      ),
                                    if (req.status.canTransitionTo(
                                      RequestStatus.completed,
                                    ))
                                      FilledButton(
                                        onPressed: () {
                                          final msg =
                                              controller.updateRequestStatus(
                                            req.requestId,
                                            RequestStatus.completed,
                                          );
                                          showAdminSnackBar(
                                            context,
                                            message: msg,
                                          );
                                        },
                                        style: FilledButton.styleFrom(
                                          minimumSize: const Size(0, 34),
                                        ),
                                        child: const Text('Complete'),
                                      ),
                                    if (req.status.canTransitionTo(
                                      RequestStatus.cancelled,
                                    ))
                                      OutlinedButton(
                                        onPressed: () {
                                          final msg =
                                              controller.updateRequestStatus(
                                            req.requestId,
                                            RequestStatus.cancelled,
                                          );
                                          showAdminSnackBar(
                                            context,
                                            message: msg,
                                            isError: true,
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AdminTheme.crimson,
                                          side: const BorderSide(
                                            color: AdminTheme.crimson,
                                          ),
                                          minimumSize: const Size(0, 34),
                                        ),
                                        child: const Text('Cancel Order'),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),

              // ── Sequential Flow Footer -> Back to Admin Home ───────────
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AdminTheme.border)),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: onBackToCategories,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 17),
                      label: const Text('Categories'),
                    ),
                    FilledButton.icon(
                      onPressed: onBackToAdminHome,
                      style: FilledButton.styleFrom(
                        backgroundColor: AdminTheme.primary,
                        minimumSize: const Size(0, 42),
                      ),
                      icon: const Icon(Icons.home_outlined, size: 17),
                      label: const Text('Back to Admin Home'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

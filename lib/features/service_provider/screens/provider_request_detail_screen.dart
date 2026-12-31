import 'package:flutter/material.dart';

import '../models/provider_models.dart';
import '../services/provider_controller.dart';
import '../widgets/provider_common_widgets.dart';
import '../widgets/provider_theme.dart';
import 'provider_chat_screens.dart';

/// Request Detail screen displaying customer message, 5-stage order progress,
/// and Accept / Decline actions (updates Firestore `"serviceRequests"` status).
class ProviderRequestDetailScreen extends StatelessWidget {
  const ProviderRequestDetailScreen({
    super.key,
    required this.controller,
    required this.requestId,
    this.onOpenChatThread,
  });

  final ServiceProviderController controller;
  final String requestId;
  final ValueChanged<String>? onOpenChatThread;

  Future<void> _updateStatus(
    BuildContext context,
    OrderLifecycleStatus nextStatus,
  ) async {
    final res = await controller.updateOrderLifecycle(
      requestId: requestId,
      nextStatus: nextStatus,
    );
    if (!context.mounted) return;
    showProviderSnackBar(context, message: res.message, isError: !res.ok);
  }

  Future<void> _confirmDecline(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Decline Service Request?'),
        content: const Text(
          'This request will be moved to Declined.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: ProviderTheme.crimson),
            child: const Text('Decline Request'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _updateStatus(context, OrderLifecycleStatus.declined);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Request Details',
          style: TextStyle(
            color: ProviderTheme.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: ProviderTheme.screenGradient),
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final req = controller.findRequestById(requestId);
            if (req == null) {
              return const Center(
                child: Text('Service request could not be found.'),
              );
            }
            final chat = controller.findChatForRequest(req.requestId);

            return ProviderResponsiveBody(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: ProviderTheme.cardDecoration(radius: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: ProviderTheme.roseTint,
                              child: Text(
                                req.customerInitials,
                                style: const TextStyle(
                                  color: ProviderTheme.berry,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    req.customerName,
                                    style: const TextStyle(
                                      color: ProviderTheme.ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Requested on ${req.dateLabel}',
                                    style: const TextStyle(
                                      color: ProviderTheme.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ProviderStatusBadge.forOrder(req.status),
                          ],
                        ),
                        const Divider(height: 24),
                        const Text(
                          'REQUESTED SERVICE',
                          style: TextStyle(
                            color: ProviderTheme.muted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          req.serviceTitle,
                          style: const TextStyle(
                            color: ProviderTheme.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.payments_outlined,
                              size: 16,
                              color: ProviderTheme.berry,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Budget: PKR ${req.budgetPkr}',
                              style: const TextStyle(
                                color: ProviderTheme.berry,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'CUSTOMER MESSAGE',
                          style: TextStyle(
                            color: ProviderTheme.muted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: ProviderTheme.bgMid,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: ProviderTheme.border),
                          ),
                          child: Text(
                            req.customerMessage,
                            style: const TextStyle(
                              color: ProviderTheme.ink,
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'ORDER STATUS PROGRESS',
                          style: TextStyle(
                            color: ProviderTheme.muted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OrderProgressStepper(status: req.status),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (req.status == OrderLifecycleStatus.pending)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: controller.isBusy
                                ? null
                                : () => _confirmDecline(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: ProviderTheme.crimson,
                              side: const BorderSide(
                                color: ProviderTheme.crimson,
                              ),
                              minimumSize: const Size(0, 48),
                            ),
                            icon: const Icon(Icons.close_rounded),
                            label: const Text('Decline'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: controller.isBusy
                                ? null
                                : () => _updateStatus(
                                      context,
                                      OrderLifecycleStatus.accepted,
                                    ),
                            style: FilledButton.styleFrom(
                              backgroundColor: ProviderTheme.emerald,
                              minimumSize: const Size(0, 48),
                            ),
                            icon: const Icon(Icons.check_rounded),
                            label: const Text('Accept'),
                          ),
                        ),
                      ],
                    )
                  else if (chat != null)
                    FilledButton.icon(
                      onPressed: () {
                        if (onOpenChatThread != null) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => ProviderChatDetailScreen(
                                controller: controller,
                                chatId: chat.chatId,
                              ),
                            ),
                          );
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProviderChatDetailScreen(
                                controller: controller,
                                chatId: chat.chatId,
                              ),
                            ),
                          );
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: ProviderTheme.berry,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                      label: const Text('Open Order Chat & Delivery'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

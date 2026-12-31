import 'package:flutter/material.dart';

import '../models/provider_models.dart';
import '../services/provider_controller.dart';
import '../widgets/provider_common_widgets.dart';
import '../widgets/provider_theme.dart';
import 'provider_chat_screens.dart';
import 'provider_request_detail_screen.dart';

/// 4. Handle Service Requests screen (`serviceRequests` Firestore collection).
/// Supports Pending, Accepted, Completed, and Declined filters plus Accept/Decline
/// and detail drill-down.
class ProviderRequestsScreen extends StatefulWidget {
  const ProviderRequestsScreen({
    super.key,
    required this.controller,
  });

  final ServiceProviderController controller;

  @override
  State<ProviderRequestsScreen> createState() => _ProviderRequestsScreenState();
}

class _ProviderRequestsScreenState extends State<ProviderRequestsScreen> {
  OrderLifecycleStatus _selectedTab = OrderLifecycleStatus.pending;

  Future<void> _acceptRequest(ServiceRequestOrder req) async {
    final res = await widget.controller.updateOrderLifecycle(
      requestId: req.requestId,
      nextStatus: OrderLifecycleStatus.accepted,
    );
    if (!mounted) return;
    showProviderSnackBar(context, message: res.message, isError: !res.ok);
  }

  Future<void> _declineRequest(ServiceRequestOrder req) async {
    final res = await widget.controller.updateOrderLifecycle(
      requestId: req.requestId,
      nextStatus: OrderLifecycleStatus.declined,
    );
    if (!mounted) return;
    showProviderSnackBar(context, message: res.message, isError: !res.ok);
  }

  @override
  Widget build(BuildContext context) {
    const filterTabs = <OrderLifecycleStatus>[
      OrderLifecycleStatus.pending,
      OrderLifecycleStatus.accepted,
      OrderLifecycleStatus.completed,
      OrderLifecycleStatus.declined,
    ];

    final items = widget.controller.requestsForTab(_selectedTab);

    return ProviderResponsiveBody(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          return ListView(
            padding: EdgeInsets.fromLTRB(
              isWide ? 24 : 16,
              16,
              isWide ? 24 : 16,
              28,
            ),
            children: [
              const Text(
                'Service Requests',
                style: TextStyle(
                  color: ProviderTheme.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Review incoming requests, accept orders, or open active delivery chats.',
                style: TextStyle(
                  color: ProviderTheme.muted,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 14),

              // Filter Tabs: Pending, Accepted, Completed, Declined
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filterTabs.map((tab) {
                    final selected = _selectedTab == tab;
                    final count =
                        widget.controller.requestsForTab(tab).length;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: selected,
                        label: Text(
                          count > 0 ? '${tab.label} ($count)' : tab.label,
                        ),
                        selectedColor: ProviderTheme.primary,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : ProviderTheme.ink,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => setState(() => _selectedTab = tab),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              if (items.isEmpty)
                ProviderEmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'No ${_selectedTab.label} requests',
                  subtitle:
                      'Incoming customer bookings in "${_selectedTab.label}" status will appear here.',
                )
              else
                ...items.map((req) {
                  final chat = widget.controller.findChatForRequest(req.requestId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProviderRequestDetailScreen(
                              controller: widget.controller,
                              requestId: req.requestId,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: ProviderTheme.cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 21,
                                  backgroundColor: ProviderTheme.roseTint,
                                  child: Text(
                                    req.customerInitials,
                                    style: const TextStyle(
                                      color: ProviderTheme.berry,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        req.customerName,
                                        style: const TextStyle(
                                          color: ProviderTheme.ink,
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        req.serviceTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: ProviderTheme.orchid,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ProviderStatusBadge.forOrder(req.status),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 14,
                                  color: ProviderTheme.muted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  req.dateLabel,
                                  style: const TextStyle(
                                    color: ProviderTheme.muted,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Icon(
                                  Icons.payments_outlined,
                                  size: 14,
                                  color: ProviderTheme.berry,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'PKR ${req.budgetPkr}',
                                  style: const TextStyle(
                                    color: ProviderTheme.berry,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '"${req.customerMessage}"',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ProviderTheme.ink,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (req.status == OrderLifecycleStatus.pending) ...[
                                  FilledButton(
                                    onPressed: widget.controller.isBusy
                                        ? null
                                        : () => _acceptRequest(req),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: ProviderTheme.emerald,
                                      minimumSize: const Size(0, 38),
                                    ),
                                    child: const Text('Accept'),
                                  ),
                                  OutlinedButton(
                                    onPressed: widget.controller.isBusy
                                        ? null
                                        : () => _declineRequest(req),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: ProviderTheme.crimson,
                                      side: const BorderSide(
                                        color: ProviderTheme.crimson,
                                      ),
                                      minimumSize: const Size(0, 38),
                                    ),
                                    child: const Text('Decline'),
                                  ),
                                ] else if (chat != null) ...[
                                  FilledButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              ProviderChatDetailScreen(
                                            controller: widget.controller,
                                            chatId: chat.chatId,
                                          ),
                                        ),
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: ProviderTheme.berry,
                                      minimumSize: const Size(0, 38),
                                    ),
                                    icon: const Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Open Order Chat'),
                                  ),
                                ],
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            ProviderRequestDetailScreen(
                                          controller: widget.controller,
                                          requestId: req.requestId,
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text('View Details'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

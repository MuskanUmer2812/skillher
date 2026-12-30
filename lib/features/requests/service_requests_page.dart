import 'package:flutter/material.dart';

import '../../core/models/skillher_models.dart';
import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';
import '../chat/chat_screen.dart';

/// WF-10 Service Requests screen implementing Flowchart 1B lifecycle:
/// Received / Sent tabs + Pending / Accepted / Completed filters + Phase 2 UC-12 Review.
class ServiceRequestsPage extends StatefulWidget {
  const ServiceRequestsPage({super.key});

  @override
  State<ServiceRequestsPage> createState() => _ServiceRequestsPageState();
}

class _ServiceRequestsPageState extends State<ServiceRequestsPage> {
  bool _showReceived = true;
  RequestStatus? _statusFilter;

  Future<void> _showDeclineDialog(String requestId) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _DeclineRequestDialog(),
    );
    if (!mounted || reason == null) return;
    SkillHerScope.of(context).updateRequestStatus(
      requestId,
      RequestStatus.rejected,
      reason: reason,
    );
  }

  Future<void> _showReviewDialog(ServiceRequest req) async {
    final result = await showDialog<({int stars, String comment, String pay})>(
      context: context,
      builder: (_) => _ReviewRequestDialog(request: req),
    );
    if (!mounted || result == null) return;
    SkillHerScope.of(context).submitRequestReviewAndPayment(
      requestId: req.requestId,
      rating: result.stars,
      comment: result.comment,
      paymentNote: result.pay,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = SkillHerScope.of(context);
    final rawList = _showReceived ? state.receivedRequests : state.sentRequests;
    final list = _statusFilter == null
        ? rawList
        : rawList.where((r) => r.status == _statusFilter).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Service Requests',
          style: TextStyle(
            color: SkillHerTheme.navy,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: SkillHerTheme.maxContentWidth(constraints.maxWidth),
            ),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
          // Received / Sent dual-tab bar matching WF-10 (Page 13).
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: SkillHerTheme.indigoTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SegmentButton(
                    label: 'Received (${state.receivedRequests.length})',
                    selected: _showReceived,
                    onTap: () => setState(() => _showReceived = true),
                  ),
                ),
                Expanded(
                  child: _SegmentButton(
                    label: 'Sent (${state.sentRequests.length})',
                    selected: !_showReceived,
                    onTap: () => setState(() => _showReceived = false),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _statusFilter == null,
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              ChoiceChip(
                label: const Text('Pending'),
                selected: _statusFilter == RequestStatus.pending,
                onSelected: (_) =>
                    setState(() => _statusFilter = RequestStatus.pending),
              ),
              ChoiceChip(
                label: const Text('Accepted'),
                selected: _statusFilter == RequestStatus.accepted,
                onSelected: (_) =>
                    setState(() => _statusFilter = RequestStatus.accepted),
              ),
              ChoiceChip(
                label: const Text('Completed'),
                selected: _statusFilter == RequestStatus.completed,
                onSelected: (_) =>
                    setState(() => _statusFilter = RequestStatus.completed),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No service requests in this status.',
                textAlign: TextAlign.center,
                style: TextStyle(color: SkillHerTheme.textSecondary),
              ),
            )
          else
            ...list.map((req) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: SkillHerTheme.proCardDecoration(radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            req.serviceTitle,
                            style: const TextStyle(
                              color: SkillHerTheme.navy,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: SkillHerTheme.indigoTint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            req.status.label,
                            style: const TextStyle(
                              color: SkillHerTheme.indigo,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _showReceived
                          ? 'From: ${req.customerName} • ${req.preferredDate}'
                          : 'To: ${req.providerName} • ${req.preferredDate}',
                      style: const TextStyle(
                        color: SkillHerTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '"${req.requestNote}"',
                      style: const TextStyle(
                        color: SkillHerTheme.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                    if (req.rating != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '★ ${req.rating}.0 • ${req.reviewComment ?? ""}',
                        style: const TextStyle(
                          color: SkillHerTheme.teal,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (_showReceived && req.status == RequestStatus.pending) ...[
                          FilledButton(
                            onPressed: () => state.updateRequestStatus(
                              req.requestId,
                              RequestStatus.accepted,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              minimumSize: const Size(0, 38),
                            ),
                            child: const Text('Accept'),
                          ),
                          FilledButton(
                            onPressed: () => _showDeclineDialog(req.requestId),
                            style: FilledButton.styleFrom(
                              backgroundColor: SkillHerTheme.rose,
                              minimumSize: const Size(0, 38),
                            ),
                            child: const Text('Decline'),
                          ),
                        ],
                        if (_showReceived && req.status == RequestStatus.accepted)
                          FilledButton(
                            onPressed: () => state.updateRequestStatus(
                              req.requestId,
                              RequestStatus.completed,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: SkillHerTheme.teal,
                              minimumSize: const Size(0, 38),
                            ),
                            child: const Text('Mark Done'),
                          ),
                        if (!_showReceived &&
                            (req.status == RequestStatus.pending ||
                                req.status == RequestStatus.accepted))
                          OutlinedButton(
                            onPressed: () => state.updateRequestStatus(
                              req.requestId,
                              RequestStatus.cancelled,
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                            ),
                            child: const Text('Cancel Request'),
                          ),
                        if (req.status == RequestStatus.completed &&
                            !_showReceived)
                          OutlinedButton(
                            onPressed: () => _showReviewDialog(req),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                            ),
                            child: const Text('Review / Payment'),
                          ),
                        OutlinedButton(
                          onPressed: () {
                            final thread = state.openOrCreateConversation(
                              peerId: _showReceived
                                  ? req.customerId
                                  : req.providerId,
                              peerName: _showReceived
                                  ? req.customerName
                                  : req.providerName,
                              contextType: 'request',
                              contextId: req.requestId,
                              contextTitle: 'Re: ${req.serviceTitle}',
                              contextStatus: req.status.label,
                            );
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ChatScreen(
                                  conversationId: thread.conversationId,
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 38),
                          ),
                          child: const Text('Open Chat'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? const Color(0xFF5B2D90) : const Color(0xFF7A688A),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _DeclineRequestDialog extends StatefulWidget {
  const _DeclineRequestDialog();

  @override
  State<_DeclineRequestDialog> createState() => _DeclineRequestDialogState();
}

class _DeclineRequestDialogState extends State<_DeclineRequestDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Decline Service Request'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: 'Optional reason (e.g., busy schedule)',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          style: FilledButton.styleFrom(
            backgroundColor: SkillHerTheme.rose,
            minimumSize: const Size(0, 40),
          ),
          child: const Text('Decline'),
        ),
      ],
    );
  }
}

class _ReviewRequestDialog extends StatefulWidget {
  const _ReviewRequestDialog({required this.request});

  final ServiceRequest request;

  @override
  State<_ReviewRequestDialog> createState() => _ReviewRequestDialogState();
}

class _ReviewRequestDialogState extends State<_ReviewRequestDialog> {
  late int _stars;
  late final TextEditingController _commentController;
  late final TextEditingController _payController;

  @override
  void initState() {
    super.initState();
    _stars = widget.request.rating ?? 5;
    _commentController =
        TextEditingController(text: widget.request.reviewComment ?? '');
    _payController =
        TextEditingController(text: widget.request.paymentNote ?? '');
  }

  @override
  void dispose() {
    _commentController.dispose();
    _payController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Review & Payment Note (UC-12)'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(5, (i) {
              return IconButton(
                icon: Icon(
                  i < _stars ? Icons.star_rounded : Icons.star_border_rounded,
                  color: Colors.amber,
                ),
                onPressed: () => setState(() => _stars = i + 1),
              );
            }),
          ),
          TextField(
            controller: _commentController,
            decoration: const InputDecoration(labelText: 'Review Comment'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _payController,
            decoration: const InputDecoration(
              labelText: 'Optional Payment Reference (Phase 2)',
              hintText: 'e.g., Cash / EasyPaisa Ref',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            stars: _stars,
            comment: _commentController.text,
            pay: _payController.text,
          )),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

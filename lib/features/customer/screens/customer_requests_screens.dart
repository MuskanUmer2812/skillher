import 'package:flutter/material.dart';

import '../../service_provider/models/provider_models.dart';
import '../../service_provider/widgets/provider_common_widgets.dart';
import '../../service_provider/widgets/provider_theme.dart';
import '../models/customer_models.dart';
import '../services/customer_controller.dart';
import '../widgets/customer_common_widgets.dart';
import 'customer_chat_screens.dart';

/// Screen 5A: Service Request Booking Form (Login Required).
/// Collects customer message, preferred date, and budget, and writes to `"serviceRequests"`.
class CustomerRequestFormScreen extends StatefulWidget {
  const CustomerRequestFormScreen({
    super.key,
    required this.controller,
    required this.service,
  });

  final CustomerController controller;
  final CustomerServiceItem service;

  @override
  State<CustomerRequestFormScreen> createState() =>
      _CustomerRequestFormScreenState();
}

class _CustomerRequestFormScreenState extends State<CustomerRequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _messageCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(text: 'Next Weekend');
  late final TextEditingController _budgetCtrl;

  @override
  void initState() {
    super.initState();
    _budgetCtrl =
        TextEditingController(text: widget.service.pricePkr.toString());
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _dateCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      _dateCtrl.text =
          '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
    }
  }

  Future<void> _submitRequest() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final budget = int.tryParse(_budgetCtrl.text.trim()) ?? 0;

    final result = await widget.controller.submitBookingRequest(
      service: widget.service,
      message: _messageCtrl.text,
      preferredDate: _dateCtrl.text,
      budgetPkr: budget,
    );
    if (!mounted) return;
    showCustomerSnackBar(
      context,
      message: result.message,
      isError: !result.ok,
    );
    if (result.ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.service;

    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: ProviderTheme.primary,
          primary: ProviderTheme.primary,
        ),
      ),
      child: Scaffold(
        backgroundColor: ProviderTheme.bgTop,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: ProviderTheme.ink,
          elevation: 0,
          title: const Text(
            'Send Service Request',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: ProviderTheme.cardDecoration(radius: 16),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 84,
                        child: ProviderImageThumbnail(image: s.image, height: 80),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.title,
                              style: const TextStyle(
                                color: ProviderTheme.ink,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Provider: ${s.providerName} • ${s.city}',
                              style: const TextStyle(
                                color: ProviderTheme.muted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Listed Price: PKR ${s.pricePkr}',
                              style: const TextStyle(
                                color: ProviderTheme.primary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: ProviderTheme.cardDecoration(radius: 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Request Details',
                          style: TextStyle(
                            color: ProviderTheme.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _messageCtrl,
                          maxLines: 4,
                          decoration: _fieldDecoration(
                            'Your Message / Requirements',
                            Icons.edit_note_outlined,
                            hint:
                                'Describe stitching measurements, design, or session requirements...',
                          ),
                          validator: (v) {
                            final text = v?.trim() ?? '';
                            if (text.length < 8) {
                              return 'Please write at least 8 characters describing what you need';
                            }
                            if (!CustomerSkillCategories.isAllowed(text)) {
                              return 'Cooking / baking requests are not allowed on SkillHer';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _dateCtrl,
                          decoration: _fieldDecoration(
                            'Preferred Date',
                            Icons.calendar_today_outlined,
                            suffix: IconButton(
                              onPressed: _pickDate,
                              icon: const Icon(Icons.date_range_outlined),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Please enter preferred delivery/appointment date';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _budgetCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _fieldDecoration(
                            'Your Budget (PKR)',
                            Icons.payments_outlined,
                          ),
                          validator: (v) {
                            final amount = int.tryParse(v?.trim() ?? '');
                            if (amount == null || amount < 100) {
                              return 'Enter a valid budget in PKR (min 100)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        AnimatedBuilder(
                          animation: widget.controller,
                          builder: (context, _) {
                            final busy = widget.controller.isBusy;
                            return FilledButton.icon(
                              onPressed: busy ? null : _submitRequest,
                              style: FilledButton.styleFrom(
                                backgroundColor: ProviderTheme.primary,
                                minimumSize: const Size(double.infinity, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: busy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded),
                              label: Text(
                                busy ? 'Sending Request...' : 'Submit Request',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(
    String label,
    IconData icon, {
    String? hint,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: true,
      prefixIcon: Icon(icon, color: ProviderTheme.primary, size: 19),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ProviderTheme.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ProviderTheme.border),
      ),
    );
  }
}

/// Screen 5B: Customer "My Requests" Tab (Login Required).
/// Shows all submitted requests with live status flow:
/// Pending -> Accepted -> In Progress -> Delivered -> Completed.
class CustomerRequestsScreen extends StatefulWidget {
  const CustomerRequestsScreen({
    super.key,
    required this.controller,
    required this.onBrowseServices,
  });

  final CustomerController controller;
  final VoidCallback onBrowseServices;

  @override
  State<CustomerRequestsScreen> createState() => _CustomerRequestsScreenState();
}

class _CustomerRequestsScreenState extends State<CustomerRequestsScreen> {
  OrderLifecycleStatus? _statusFilter;

  static const List<OrderLifecycleStatus> _filters = <OrderLifecycleStatus>[
    OrderLifecycleStatus.pending,
    OrderLifecycleStatus.accepted,
    OrderLifecycleStatus.inProgress,
    OrderLifecycleStatus.delivered,
    OrderLifecycleStatus.completed,
  ];

  OrderLifecycleStatus? _nextStage(OrderLifecycleStatus current) {
    return switch (current) {
      OrderLifecycleStatus.pending => OrderLifecycleStatus.accepted,
      OrderLifecycleStatus.accepted => OrderLifecycleStatus.inProgress,
      OrderLifecycleStatus.inProgress => OrderLifecycleStatus.delivered,
      OrderLifecycleStatus.delivered => OrderLifecycleStatus.completed,
      OrderLifecycleStatus.completed || OrderLifecycleStatus.declined => null,
    };
  }

  void _openChatForRequest(CustomerServiceRequest req) {
    final thread =
        widget.controller.findAcceptedChatForProvider(req.providerId);
    if (thread == null) {
      showCustomerSnackBar(
        context,
        message: 'Chat will appear once ${req.providerName} accepts the order.',
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerChatScreen(
          controller: widget.controller,
          chatId: thread.chatId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final all = widget.controller.myRequests;
        final filtered = _statusFilter == null
            ? all
            : all.where((r) => r.status == _statusFilter).toList();

        return ProviderResponsiveBody(
          child: Column(
            children: [
              // ── Status Filter Bar ────────────────────────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: ProviderTheme.cardDecoration(radius: 16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text('All (${all.length})'),
                          selected: _statusFilter == null,
                          selectedColor: ProviderTheme.primary,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _statusFilter == null
                                ? Colors.white
                                : ProviderTheme.ink,
                          ),
                          onSelected: (_) =>
                              setState(() => _statusFilter = null),
                        ),
                      ),
                      ..._filters.map((status) {
                        final selected = _statusFilter == status;
                        final count =
                            all.where((r) => r.status == status).length;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text('${status.label} ($count)'),
                            selected: selected,
                            selectedColor: ProviderTheme.primary,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color:
                                  selected ? Colors.white : ProviderTheme.ink,
                            ),
                            onSelected: (_) => setState(
                              () => _statusFilter = selected ? null : status,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              // ── Requests List ────────────────────────────────────────────
              Expanded(
                child: filtered.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          ProviderEmptyState(
                            icon: Icons.assignment_outlined,
                            title: _statusFilter == null
                                ? 'No service requests yet'
                                : 'No ${_statusFilter!.label} requests',
                            subtitle:
                                'Explore verified women services and send your first request.',
                            actionLabel: 'Browse Services',
                            onAction: widget.onBrowseServices,
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final req = filtered[index];
                          final next = _nextStage(req.status);
                          final canChat =
                              req.status != OrderLifecycleStatus.pending &&
                                  req.status != OrderLifecycleStatus.declined;

                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration:
                                ProviderTheme.cardDecoration(radius: 18),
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
                                            req.serviceTitle,
                                            style: const TextStyle(
                                              color: ProviderTheme.ink,
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'Provider: ${req.providerName}',
                                            style: const TextStyle(
                                              color: ProviderTheme.muted,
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
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 6,
                                  children: [
                                    Text(
                                      'Date: ${req.dateLabel}',
                                      style: const TextStyle(
                                        color: ProviderTheme.muted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'Budget: PKR ${req.budgetPkr}',
                                      style: const TextStyle(
                                        color: ProviderTheme.primary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  req.message,
                                  style: const TextStyle(
                                    color: ProviderTheme.ink,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                OrderProgressStepper(status: req.status),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (canChat)
                                      FilledButton.icon(
                                        onPressed: () =>
                                            _openChatForRequest(req),
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              ProviderTheme.primary,
                                          minimumSize: const Size(0, 40),
                                        ),
                                        icon: const Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 16,
                                        ),
                                        label: const Text('Chat with Provider'),
                                      ),
                                    if (next != null)
                                      OutlinedButton(
                                        onPressed: () async {
                                          final res = await widget.controller
                                              .advanceRequestStatus(
                                            requestId: req.requestId,
                                            nextStatus: next,
                                          );
                                          if (!context.mounted) return;
                                          showCustomerSnackBar(
                                            context,
                                            message: res.message,
                                            isError: !res.ok,
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              ProviderTheme.primary,
                                          minimumSize: const Size(0, 40),
                                        ),
                                        child: Text(
                                          next == OrderLifecycleStatus.accepted
                                              ? 'Demo: Provider Accept'
                                              : 'Demo: Mark ${next.label}',
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

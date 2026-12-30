import 'package:flutter/material.dart';

import '../../core/hci/skillher_hci.dart';
import '../../core/models/skillher_models.dart';
import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';
import '../chat/chat_screen.dart';

/// WF-08 Service Detail & Booking Request screen aligned with SkillHer SRS Page 12.
class ServiceDetailPage extends StatefulWidget {
  const ServiceDetailPage({
    super.key,
    required this.service,
  });

  final ServiceListing service;

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  final PageController _galleryController = PageController();
  int _galleryIndex = 0;

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  String _formatPkr(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }

  Future<void> _openRequestSheet() async {
    final state = SkillHerScope.of(context);
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ServiceBookingModal(
        service: widget.service,
        isUrdu: state.isUrdu,
        onSubmit: (date, note) {
          state.submitServiceRequest(
            service: widget.service,
            preferredDate: date,
            requestNote: note,
          );
        },
      ),
    );

    if (!mounted || submitted != true) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Request sent for "${widget.service.title}" (status: pending).',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = SkillHerScope.of(context);
    final service = widget.service;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Service Details',
          style: TextStyle(
            color: SkillHerTheme.navy,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text('Saved "${service.title}" to favorites.')),
                );
            },
            icon: const Icon(Icons.favorite_border_rounded, color: SkillHerTheme.rose),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _galleryController,
              itemCount: service.galleryLabels.length,
              onPageChanged: (i) => setState(() => _galleryIndex = i),
              itemBuilder: (context, index) {
                final palette =
                    SkillHerTheme.categoryPalette(service.categoryId);
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[palette.gradStart, palette.gradEnd],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: SkillHerTheme.border),
                    boxShadow: SkillHerTheme.elevatedShadow,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: palette.circleBg,
                        child: Icon(
                          service.icon,
                          size: 32,
                          color: palette.iconColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${service.galleryLabels[index]} (${index + 1}/${service.galleryLabels.length})',
                        style: const TextStyle(
                          color: SkillHerTheme.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(service.galleryLabels.length, (i) {
              final active = i == _galleryIndex;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 18 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: active ? const Color(0xFFEC4899) : SkillHerTheme.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Text(
            '${service.categoryLabel} • ${service.deliveryMode}',
            style: const TextStyle(
              color: SkillHerTheme.teal,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            service.title,
            style: const TextStyle(
              color: SkillHerTheme.navy,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'PKR ${_formatPkr(service.priceMinPkr)} – ${_formatPkr(service.priceMaxPkr)} / ${service.pricingUnit}',
            style: const TextStyle(
              color: Color(0xFFDB2777),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SkillHerTheme.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFFCE7F3),
                  child: Text(
                    service.providerName.substring(0, 2).toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF5B2D90),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            service.providerName,
                            style: const TextStyle(
                              color: SkillHerTheme.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (service.isProviderVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: SkillHerTheme.teal,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        service.ratingAvg > 0
                            ? '${service.ratingAvg}★ • ${service.orderCount} completed'
                            : '${service.orderCount} completed orders',
                        style: const TextStyle(
                          color: SkillHerTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            service.description,
            style: const TextStyle(
              color: SkillHerTheme.textPrimary,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: OutlinedButton(
                  onPressed: () {
                    final thread = state.openOrCreateConversation(
                      peerId: service.providerId,
                      peerName: service.providerName,
                      contextType: 'request',
                      contextId: service.serviceId,
                      contextTitle: 'Re: ${service.title}',
                      contextStatus: 'Inquiry',
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ChatScreen(conversationId: thread.conversationId),
                      ),
                    );
                  },
                  child: const Text('Chat'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _openRequestSheet,
                  style: FilledButton.styleFrom(
                    backgroundColor: SkillHerTheme.teal,
                  ),
                  child: const Text('Request Service'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceBookingModal extends StatefulWidget {
  const _ServiceBookingModal({
    required this.service,
    required this.isUrdu,
    required this.onSubmit,
  });

  final ServiceListing service;
  final bool isUrdu;
  final void Function(String date, String note) onSubmit;

  @override
  State<_ServiceBookingModal> createState() => _ServiceBookingModalState();
}

class _ServiceBookingModalState extends State<_ServiceBookingModal> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _dateController =
      TextEditingController(text: '12 Jan 2027');
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _dateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    const months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    _dateController.text =
        '${picked.day} ${months[picked.month - 1]} ${picked.year}';
  }

  void _appendNote(String chip) {
    final cur = _noteController.text.trim();
    if (cur.isEmpty) {
      _noteController.text = chip;
    } else if (!cur.contains(chip)) {
      _noteController.text = '$cur, $chip';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final notes = SkillHerStrings.quickBookingNotes(widget.isUrdu);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'REQUEST FORM (WF-08)',
                style: TextStyle(
                  color: SkillHerTheme.teal,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.service.title,
                style: const TextStyle(
                  color: SkillHerTheme.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Preferred Date',
                  prefixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Request Note',
                  hintText: 'e.g., 2 formal suits, custom lace...',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter or select your request details';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: notes
                    .map(
                      (n) => ActionChip(
                        label: Text(n, style: const TextStyle(fontSize: 11)),
                        backgroundColor: const Color(0xFFFCE7F3),
                        onPressed: () => _appendNote(n),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              const Text(
                'Optional: Payment info discussed in Phase 2 (UC-12)',
                style: TextStyle(
                  color: SkillHerTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  widget.onSubmit(
                    _dateController.text.trim(),
                    _noteController.text.trim(),
                  );
                  Navigator.of(context).pop(true);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: SkillHerTheme.teal,
                ),
                child: const Text('Submit Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

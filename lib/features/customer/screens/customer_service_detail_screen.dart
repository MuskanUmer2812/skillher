import 'package:flutter/material.dart';

import '../../service_provider/models/provider_models.dart';
import '../../service_provider/widgets/provider_common_widgets.dart';
import '../../service_provider/widgets/provider_theme.dart';
import '../models/customer_models.dart';
import '../services/customer_controller.dart';
import '../widgets/customer_common_widgets.dart';
import 'customer_chat_screens.dart';
import 'customer_requests_screens.dart';

/// Screen 3: Service Detail & Woman Service Provider Profile + Portfolio.
/// Guests can view everything freely. Tapping "Request Service" or "Chat"
/// as a Guest redirects to Register/Login with a clear prompt and brings the
/// Customer right back to this exact service after authentication.
class CustomerServiceDetailScreen extends StatefulWidget {
  const CustomerServiceDetailScreen({
    super.key,
    required this.controller,
    required this.service,
    required this.onRequireAuth,
  });

  final CustomerController controller;
  final CustomerServiceItem service;
  final Future<bool> Function(String promptMessage) onRequireAuth;

  @override
  State<CustomerServiceDetailScreen> createState() =>
      _CustomerServiceDetailScreenState();
}

class _CustomerServiceDetailScreenState
    extends State<CustomerServiceDetailScreen> {
  CustomerProviderProfile? _providerProfile;
  bool _loadingProvider = true;

  @override
  void initState() {
    super.initState();
    _loadProvider();
  }

  Future<void> _loadProvider() async {
    final profile =
        await widget.controller.loadProviderProfile(widget.service.providerId);
    if (!mounted) return;
    setState(() {
      _providerProfile = profile;
      _loadingProvider = false;
    });
  }

  Future<void> _handleRequestService() async {
    if (!widget.controller.isLoggedIn) {
      final authenticated = await widget.onRequireAuth(
        'Service lene ke liye pehle Register ya Login karein.',
      );
      if (!mounted || !authenticated) return;
      showCustomerSnackBar(
        context,
        message:
            'Login complete! Ab aap "${widget.service.title}" request kar sakte hain.',
      );
      return;
    }

    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CustomerRequestFormScreen(
          controller: widget.controller,
          service: widget.service,
        ),
      ),
    );
  }

  Future<void> _handleChatTap() async {
    if (!widget.controller.isLoggedIn) {
      final authenticated = await widget.onRequireAuth(
        'Provider se chat karne ke liye pehle Register ya Login karein.',
      );
      if (!mounted || !authenticated) return;
      showCustomerSnackBar(
        context,
        message:
            'Welcome back! Service "${widget.service.title}" par wapas aa gaye hain.',
      );
      return;
    }

    final acceptedThread = widget.controller
        .findAcceptedChatForProvider(widget.service.providerId);
    if (acceptedThread == null) {
      showCustomerSnackBar(
        context,
        message:
            'Chat unlocks after ${widget.service.providerName} accepts your request. Send a Request Service first.',
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerChatScreen(
          controller: widget.controller,
          chatId: acceptedThread.chatId,
        ),
      ),
    );
  }

  void _showPortfolioPreview(PortfolioWorkItem item) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProviderImageThumbnail(image: item.image, height: 150),
            const SizedBox(height: 12),
            Text(
              item.category,
              style: const TextStyle(
                color: ProviderTheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.description,
              style: const TextStyle(
                color: ProviderTheme.ink,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
            child: const Text('Close'),
          ),
        ],
      ),
    );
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
      child: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          return Scaffold(
            backgroundColor: ProviderTheme.bgTop,
            appBar: AppBar(
              backgroundColor: Colors.white,
              foregroundColor: ProviderTheme.ink,
              elevation: 0,
              title: Text(
                s.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            body: ProviderResponsiveBody(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                children: [
                  // ── Service Overview Card ─────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: ProviderTheme.cardDecoration(radius: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProviderImageThumbnail(image: s.image, height: 180),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _InfoPill(
                              icon: Icons.category_outlined,
                              label: s.category,
                              highlighted: true,
                            ),
                            _InfoPill(
                              icon: s.deliveryMode == 'Online'
                                  ? Icons.laptop_mac_outlined
                                  : Icons.home_outlined,
                              label: s.deliveryMode,
                            ),
                            _InfoPill(
                              icon: Icons.schedule_outlined,
                              label: s.deliveryTime,
                            ),
                            _InfoPill(
                              icon: Icons.location_on_outlined,
                              label: s.city,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.title,
                          style: const TextStyle(
                            color: ProviderTheme.ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'PKR ${s.pricePkr}',
                          style: const TextStyle(
                            color: ProviderTheme.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Service Description',
                          style: TextStyle(
                            color: ProviderTheme.ink,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.description,
                          style: const TextStyle(
                            color: ProviderTheme.muted,
                            fontSize: 13.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Provider Woman Profile + Portfolio Card ───────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: ProviderTheme.cardDecoration(radius: 20),
                    child: _loadingProvider
                        ? const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : _buildProviderSection(),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: ProviderTheme.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _handleChatTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ProviderTheme.primary,
                          side: const BorderSide(color: ProviderTheme.primary),
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        label: const Text(
                          'Chat',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _handleRequestService,
                        style: FilledButton.styleFrom(
                          backgroundColor: ProviderTheme.primary,
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.send_rounded),
                        label: const Text(
                          'Request Service',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProviderSection() {
    final profile = _providerProfile;
    if (profile == null) {
      return Text(
        'Service Provider: ${widget.service.providerName}',
        style: const TextStyle(
          color: ProviderTheme.ink,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Service Provider Profile',
          style: TextStyle(
            color: ProviderTheme.ink,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: ProviderTheme.primaryTint,
              child: Text(
                profile.initials,
                style: const TextStyle(
                  color: ProviderTheme.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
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
                      Flexible(
                        child: Text(
                          profile.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ProviderTheme.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: ProviderTheme.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: ProviderTheme.primary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${profile.rating.toStringAsFixed(1)} (${profile.reviewCount} reviews) • ${profile.city}',
                        style: const TextStyle(
                          color: ProviderTheme.muted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          profile.bio,
          style: const TextStyle(
            color: ProviderTheme.muted,
            fontSize: 13,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: profile.skills
              .map(
                (skill) => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: ProviderTheme.primaryTint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    skill,
                    style: const TextStyle(
                      color: ProviderTheme.primary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        const Text(
          'Portfolio Showcase',
          style: TextStyle(
            color: ProviderTheme.ink,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        if (profile.portfolio.isEmpty)
          const Text(
            'No portfolio samples uploaded yet.',
            style: TextStyle(color: ProviderTheme.muted, fontSize: 12.5),
          )
        else
          SizedBox(
            height: 164,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: profile.portfolio.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final work = profile.portfolio[index];
                return InkWell(
                  onTap: () => _showPortfolioPreview(work),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 168,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: ProviderTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProviderImageThumbnail(image: work.image, height: 84),
                        const SizedBox(height: 8),
                        Text(
                          work.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ProviderTheme.ink,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          work.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ProviderTheme.muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: highlighted ? ProviderTheme.primaryTint : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: highlighted ? ProviderTheme.primary : ProviderTheme.muted,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: highlighted ? ProviderTheme.primary : ProviderTheme.ink,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

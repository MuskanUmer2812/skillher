import 'package:flutter/material.dart';

import '../../service_provider/widgets/provider_common_widgets.dart';
import '../../service_provider/widgets/provider_theme.dart';
import '../models/customer_models.dart';
import '../services/customer_controller.dart';
import '../widgets/customer_common_widgets.dart';

/// Screen 6A: Customer Chat List (Login Required).
/// Shows conversations only with Woman Service Providers who accepted a request.
class CustomerChatListScreen extends StatelessWidget {
  const CustomerChatListScreen({
    super.key,
    required this.controller,
    required this.onViewRequests,
  });

  final CustomerController controller;
  final VoidCallback onViewRequests;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final threads = controller.acceptedChats;

        return ProviderResponsiveBody(
          child: threads.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ProviderEmptyState(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'No active chats yet',
                      subtitle:
                          'Chat unlocks automatically once a Service Provider accepts your request.',
                      actionLabel: 'View My Requests',
                      onAction: onViewRequests,
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  itemCount: threads.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final thread = threads[index];
                    return InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CustomerChatScreen(
                              controller: controller,
                              chatId: thread.chatId,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: ProviderTheme.cardDecoration(radius: 18),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: ProviderTheme.primaryTint,
                              child: Text(
                                thread.providerInitials,
                                style: const TextStyle(
                                  color: ProviderTheme.primary,
                                  fontWeight: FontWeight.w800,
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
                                      Expanded(
                                        child: Text(
                                          thread.providerName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: ProviderTheme.ink,
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        thread.lastAtLabel,
                                        style: const TextStyle(
                                          color: ProviderTheme.muted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    thread.serviceTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: ProviderTheme.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          thread.lastMessage,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: ProviderTheme.muted,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ProviderStatusBadge.forOrder(
                                        thread.orderStatus,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

/// Screen 6B: Real-time Chat Screen backed by `chats/{chatId}/messages`.
class CustomerChatScreen extends StatefulWidget {
  const CustomerChatScreen({
    super.key,
    required this.controller,
    required this.chatId,
  });

  final CustomerController controller;
  final String chatId;

  @override
  State<CustomerChatScreen> createState() => _CustomerChatScreenState();
}

class _CustomerChatScreenState extends State<CustomerChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();
    final res = await widget.controller.sendChatMessage(
      chatId: widget.chatId,
      text: text,
    );
    if (!mounted) return;
    if (!res.ok) {
      showCustomerSnackBar(context, message: res.message, isError: true);
    }
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
          CustomerChatThread? thread;
          for (final item in widget.controller.acceptedChats) {
            if (item.chatId == widget.chatId) {
              thread = item;
              break;
            }
          }

          return Scaffold(
            backgroundColor: ProviderTheme.bgTop,
            appBar: AppBar(
              backgroundColor: Colors.white,
              foregroundColor: ProviderTheme.ink,
              elevation: 0,
              title: thread == null
                  ? const Text('Chat')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          thread.providerName,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${thread.serviceTitle} • ${thread.orderStatus.label}',
                          style: const TextStyle(
                            color: ProviderTheme.muted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: StreamBuilder<List<CustomerChatMessage>>(
                    stream: widget.controller.watchMessages(widget.chatId),
                    initialData: thread?.messages ?? const [],
                    builder: (context, snapshot) {
                      final messages = snapshot.data ?? const [];
                      if (messages.isEmpty) {
                        return const Center(
                          child: Text(
                            'Say hello to start coordinating your order.',
                            style: TextStyle(color: ProviderTheme.muted),
                          ),
                        );
                      }
                      return ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        itemCount: messages.length,
                        itemBuilder: (context, i) {
                          final msg = messages[i];
                          if (msg.isSystemNote) {
                            return Center(
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: ProviderTheme.primaryTint,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  msg.text,
                                  style: const TextStyle(
                                    color: ProviderTheme.primaryDark,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          }

                          final fromMe = msg.isFromCustomer;
                          return Align(
                            alignment: fromMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 320),
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: fromMe
                                    ? ProviderTheme.primary
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: fromMe
                                    ? null
                                    : Border.all(color: ProviderTheme.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    msg.text,
                                    style: TextStyle(
                                      color: fromMe
                                          ? Colors.white
                                          : ProviderTheme.ink,
                                      fontSize: 13.5,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    msg.sentAtLabel,
                                    style: TextStyle(
                                      color: fromMe
                                          ? Colors.white.withValues(alpha: 0.78)
                                          : ProviderTheme.muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border:
                          Border(top: BorderSide(color: ProviderTheme.border)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _msgCtrl,
                            onSubmitted: (_) => _sendMessage(),
                            decoration: InputDecoration(
                              hintText: 'Write a message...',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: const BorderSide(
                                  color: ProviderTheme.border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: const BorderSide(
                                  color: ProviderTheme.border,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _sendMessage,
                          style: FilledButton.styleFrom(
                            backgroundColor: ProviderTheme.primary,
                            minimumSize: const Size(48, 46),
                            padding: EdgeInsets.zero,
                            shape: const CircleBorder(),
                          ),
                          child: const Icon(Icons.send_rounded, size: 19),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

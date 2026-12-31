import 'package:flutter/material.dart';

import '../models/provider_models.dart';
import '../services/provider_controller.dart';
import '../widgets/provider_common_widgets.dart';
import '../widgets/provider_theme.dart';

/// 5A. Chat List showing customers whose service requests are accepted.
class ProviderChatListScreen extends StatelessWidget {
  const ProviderChatListScreen({
    super.key,
    required this.controller,
  });

  final ServiceProviderController controller;

  @override
  Widget build(BuildContext context) {
    final threads = controller.acceptedCustomerChats;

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
                'Order Chats',
                style: TextStyle(
                  color: ProviderTheme.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Real-time customer messaging & delivery tracking for accepted orders.',
                style: TextStyle(
                  color: ProviderTheme.muted,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 14),
              if (threads.isEmpty)
                const ProviderEmptyState(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'No active customer chats',
                  subtitle:
                      'Accept a pending service request to start chatting and delivering your order.',
                )
              else
                ...threads.map(
                  (thread) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProviderChatDetailScreen(
                              controller: controller,
                              chatId: thread.chatId,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: ProviderTheme.cardDecoration(),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: ProviderTheme.berry,
                              child: Text(
                                thread.customerInitials,
                                style: const TextStyle(
                                  color: Colors.white,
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          thread.customerName,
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
                                      ProviderStatusBadge.forOrder(
                                        thread.orderStatus,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    thread.serviceTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: ProviderTheme.orchid,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          thread.lastMessage,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: ProviderTheme.muted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        thread.lastAtLabel,
                                        style: const TextStyle(
                                          color: ProviderTheme.muted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// 5B. Chat & Deliver Service screen backed by Firestore `chats/{chatId}/messages`
/// stream with Start Work, Mark as Delivered, and Mark as Completed lifecycle actions.
class ProviderChatDetailScreen extends StatefulWidget {
  const ProviderChatDetailScreen({
    super.key,
    required this.controller,
    required this.chatId,
  });

  final ServiceProviderController controller;
  final String chatId;

  @override
  State<ProviderChatDetailScreen> createState() =>
      _ProviderChatDetailScreenState();
}

class _ProviderChatDetailScreenState extends State<ProviderChatDetailScreen> {
  final TextEditingController _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _advanceOrderStatus(
    String requestId,
    OrderLifecycleStatus nextStatus,
  ) async {
    final res = await widget.controller.updateOrderLifecycle(
      requestId: requestId,
      nextStatus: nextStatus,
    );
    if (!mounted) return;
    showProviderSnackBar(context, message: res.message, isError: !res.ok);
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text;
    final res = await widget.controller.sendChatText(
      chatId: widget.chatId,
      text: text,
    );
    if (!mounted) return;
    if (res.ok) {
      _msgCtrl.clear();
    } else {
      showProviderSnackBar(context, message: res.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        ProviderChatThread? thread;
        for (final c in widget.controller.chats) {
          if (c.chatId == widget.chatId) {
            thread = c;
            break;
          }
        }

        if (thread == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Order Chat')),
            body: const Center(child: Text('Conversation not found.')),
          );
        }

        final status = thread.orderStatus;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  thread.customerName,
                  style: const TextStyle(
                    color: ProviderTheme.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  thread.serviceTitle,
                  style: const TextStyle(
                    color: ProviderTheme.orchid,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ProviderStatusBadge.forOrder(status),
              ),
            ],
          ),
          body: Container(
            decoration:
                const BoxDecoration(gradient: ProviderTheme.screenGradient),
            child: ProviderResponsiveBody(
              child: Column(
                children: [
                  // Order Progress + Delivery Controls Panel
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                    padding: const EdgeInsets.all(12),
                    decoration: ProviderTheme.cardDecoration(radius: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OrderProgressStepper(status: status),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: (!widget.controller.isBusy &&
                                      status.canTransitionTo(
                                        OrderLifecycleStatus.inProgress,
                                      ))
                                  ? () => _advanceOrderStatus(
                                        thread!.requestId,
                                        OrderLifecycleStatus.inProgress,
                                      )
                                  : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: ProviderTheme.primary,
                                minimumSize: const Size(0, 38),
                              ),
                              icon: const Icon(Icons.play_arrow_rounded, size: 17),
                              label: const Text('Start Work'),
                            ),
                            FilledButton.icon(
                              onPressed: (!widget.controller.isBusy &&
                                      status.canTransitionTo(
                                        OrderLifecycleStatus.delivered,
                                      ))
                                  ? () => _advanceOrderStatus(
                                        thread!.requestId,
                                        OrderLifecycleStatus.delivered,
                                      )
                                  : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: ProviderTheme.teal,
                                minimumSize: const Size(0, 38),
                              ),
                              icon: const Icon(
                                Icons.local_shipping_outlined,
                                size: 16,
                              ),
                              label: const Text('Mark as Delivered'),
                            ),
                            FilledButton.icon(
                              onPressed: (!widget.controller.isBusy &&
                                      status.canTransitionTo(
                                        OrderLifecycleStatus.completed,
                                      ))
                                  ? () => _advanceOrderStatus(
                                        thread!.requestId,
                                        OrderLifecycleStatus.completed,
                                      )
                                  : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: ProviderTheme.emerald,
                                minimumSize: const Size(0, 38),
                              ),
                              icon: const Icon(
                                Icons.verified_outlined,
                                size: 16,
                              ),
                              label: const Text('Mark as Completed'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Real-time Messages List (`chats/{chatId}/messages`)
                  Expanded(
                    child: StreamBuilder<List<ProviderChatMessage>>(
                      stream: widget.controller.watchMessages(thread.chatId),
                      initialData: thread.messages,
                      builder: (context, snapshot) {
                        final messages =
                            snapshot.data ?? const <ProviderChatMessage>[];
                        if (messages.isEmpty) {
                          return const Center(
                            child: Text(
                              'No messages yet. Say Assalam-o-Alaikum!',
                              style: TextStyle(color: ProviderTheme.muted),
                            ),
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          itemCount: messages.length,
                          itemBuilder: (_, index) {
                            final msg = messages[index];
                            if (msg.isSystemNote) {
                              return Center(
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ProviderTheme.orchidTint,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    msg.text,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: ProviderTheme.orchid,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              );
                            }

                            final isMe = msg.isFromProvider;
                            return Align(
                              alignment: isMe
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                constraints:
                                    const BoxConstraints(maxWidth: 320),
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? ProviderTheme.berry
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: isMe
                                      ? null
                                      : Border.all(color: ProviderTheme.border),
                                  boxShadow: ProviderTheme.cardShadow,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      msg.text,
                                      style: TextStyle(
                                        color: isMe
                                            ? Colors.white
                                            : ProviderTheme.ink,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      msg.sentAtLabel,
                                      style: TextStyle(
                                        color: isMe
                                            ? const Color(0xFFE0E7FF)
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

                  // Bottom Composer
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: ProviderTheme.border)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _msgCtrl,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _sendMessage(),
                              decoration: const InputDecoration(
                                hintText: 'Message customer or share delivery update...',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: _sendMessage,
                            style: IconButton.styleFrom(
                              backgroundColor: ProviderTheme.berry,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.send_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/models/skillher_models.dart';
import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';

/// WF-11 Real-Time Chat Screen aligned with SkillHer SRS Page 13.
/// Shows context banner, attachment tags, read ticks (✓ / ✓✓), and live composer.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
  });

  final String conversationId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _pendingAttachment;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final state = SkillHerScope.of(context);
    final text = _messageController.text.trim();
    if (text.isEmpty && _pendingAttachment == null) return;

    state.sendChatMessage(
      conversationId: widget.conversationId,
      text: text,
      attachmentLabel: _pendingAttachment,
    );
    _messageController.clear();
    setState(() => _pendingAttachment = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  void _pickMockAttachment() {
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Attach Media (Firebase Storage)',
              style: TextStyle(
                color: SkillHerTheme.navy,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.image_outlined, color: SkillHerTheme.teal),
              title: const Text('design_sample.jpg (Image ≤ 5 MB)'),
              onTap: () => Navigator.of(ctx).pop('design_sample.jpg'),
            ),
            ListTile(
              leading: const Icon(
                Icons.picture_as_pdf_outlined,
                color: SkillHerTheme.rose,
              ),
              title: const Text('tutorial_notes.pdf (PDF ≤ 15 MB)'),
              onTap: () => Navigator.of(ctx).pop('tutorial_notes.pdf'),
            ),
          ],
        ),
      ),
    ).then((picked) {
      if (picked != null && mounted) {
        setState(() => _pendingAttachment = picked);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = SkillHerScope.of(context);
    final thread = state.conversations.firstWhere(
      (c) => c.conversationId == widget.conversationId,
      orElse: () => state.conversations.first,
    );
    final myId = state.currentUser.userId;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFFCE7F3),
              child: Text(
                thread.peerInitials,
                style: const TextStyle(
                  color: Color(0xFF5B2D90),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    thread.peerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SkillHerTheme.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: thread.isPeerOnline
                              ? Colors.green
                              : SkillHerTheme.textSecondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        thread.isPeerOnline ? 'Online' : 'Offline',
                        style: const TextStyle(
                          color: SkillHerTheme.textSecondary,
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
      body: Column(
        children: [
          // Context Banner from WF-11 (e.g., "Re: Custom Bridal Stitching • Accepted")
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF3E8FF),
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1D4EA)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    thread.contextTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF5B2D90),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    thread.contextStatus,
                    style: const TextStyle(
                      color: SkillHerTheme.teal,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: thread.messages.length,
              itemBuilder: (context, index) {
                final msg = thread.messages[index];
                final isMine = msg.senderId == myId;
                return _MessageBubble(message: msg, isMine: isMine);
              },
            ),
          ),
          if (_pendingAttachment != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: const Color(0xFFFCE7F3),
              child: Row(
                children: [
                  const Icon(
                    Icons.attach_file,
                    size: 16,
                    color: Color(0xFFDB2777),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _pendingAttachment!,
                      style: const TextStyle(
                        color: Color(0xFF5B2D90),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () => setState(() => _pendingAttachment = null),
                  ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: SkillHerTheme.border)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _pickMockAttachment,
                    tooltip: 'Attach image or PDF',
                    icon: const Icon(
                      Icons.attach_file_rounded,
                      color: SkillHerTheme.teal,
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: SkillHerTheme.navy,
                    child: IconButton(
                      onPressed: _send,
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMine,
  });

  final ChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isMine ? SkillHerTheme.navy : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: isMine ? null : Border.all(color: SkillHerTheme.border),
          ),
          child: Column(
            crossAxisAlignment:
                isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (message.attachmentLabel != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: isMine
                        ? const Color(0x26FFFFFF)
                        : SkillHerTheme.infoSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.insert_drive_file_outlined,
                        size: 16,
                        color: isMine ? Colors.white : SkillHerTheme.teal,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          message.attachmentLabel!,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isMine ? Colors.white : SkillHerTheme.navy,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Text(
                message.text,
                style: TextStyle(
                  color: isMine ? Colors.white : SkillHerTheme.textPrimary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isMine
                    ? '${message.sentAtLabel} ${message.isRead ? "✓✓" : "✓"}'
                    : message.sentAtLabel,
                style: TextStyle(
                  color: isMine
                      ? const Color(0xFFCBD5E1)
                      : SkillHerTheme.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

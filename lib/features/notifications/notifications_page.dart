import 'package:flutter/material.dart';

import '../../core/models/skillher_models.dart';
import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';
import '../chat/chat_screen.dart';
import '../requests/service_requests_page.dart';
import '../services/service_detail_page.dart';

/// WF-12 Notifications Center aligned with SkillHer SRS Page 13.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  void _openDeepLink(BuildContext context, AppNotification notif) {
    final state = SkillHerScope.of(context);
    state.markNotificationRead(notif.notificationId);

    if (notif.refType == 'conversation') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen(conversationId: notif.refId),
        ),
      );
      return;
    }
    if (notif.refType == 'service_request') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const ServiceRequestsPage(),
        ),
      );
      return;
    }
    if (notif.refType == 'service') {
      final matched = state.activeServices.where((s) => s.serviceId == notif.refId);
      if (matched.isNotEmpty) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ServiceDetailPage(service: matched.first),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = SkillHerScope.of(context);
    final todayList = state.notifications.where((n) => n.isToday).toList();
    final earlierList = state.notifications.where((n) => !n.isToday).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: SkillHerTheme.navy,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: state.markAllNotificationsRead,
            child: const Text('Mark Read'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (todayList.isNotEmpty) ...[
            const Text(
              'TODAY',
              style: TextStyle(
                color: SkillHerTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ...todayList.map(
              (n) => _NotifCard(
                notification: n,
                onTap: () => _openDeepLink(context, n),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (earlierList.isNotEmpty) ...[
            const Text(
              'EARLIER',
              style: TextStyle(
                color: SkillHerTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ...earlierList.map(
              (n) => _NotifCard(
                notification: n,
                onTap: () => _openDeepLink(context, n),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  const _NotifCard({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFF1D4EA)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: notification.isRead
              ? SkillHerTheme.infoSurface
              : const Color(0xFFFCE7F3),
          child: Icon(
            notification.type == 'chat'
                ? Icons.chat_bubble_outline
                : notification.type == 'admin'
                    ? Icons.verified_outlined
                    : Icons.assignment_outlined,
            color: notification.isRead
                ? SkillHerTheme.navy
                : const Color(0xFFDB2777),
          ),
        ),
        title: Row(
          children: [
            if (!notification.isRead)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 6),
                decoration: const BoxDecoration(
                  color: Color(0xFFEC4899),
                  shape: BoxShape.circle,
                ),
              ),
            Expanded(
              child: Text(
                notification.title,
                style: const TextStyle(
                  color: SkillHerTheme.navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text('${notification.body}\n${notification.timeLabel}'),
        isThreeLine: true,
      ),
    );
  }
}

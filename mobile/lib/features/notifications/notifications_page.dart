import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../data/models/app_notification.dart';
import '../../state/app_scope.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final notifications = state.notifications;
    final unread = state.unreadNotificationCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: <Widget>[
          if (unread > 0)
            TextButton(
              onPressed: state.markAllNotificationsRead,
              child: const Text('Mark all read'),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: PageBody(
        onRefresh: state.refresh,
        children: <Widget>[
          InfoBanner(
            tone: BannerTone.info,
            title: unread == 0 ? 'All caught up' : '$unread unread',
            message:
                'In-app notifications cover announcements and relevant status '
                'changes. Push delivery is not configured in this build.',
            icon: Icons.notifications_none_rounded,
          ),
          Gap.md,
          if (notifications.isEmpty)
            const EmptyState(
              title: 'No notifications',
              message:
                  'Announcements and status updates will appear here when they '
                  'are available.',
              icon: Icons.notifications_none_rounded,
            )
          else
            ...notifications.map(
              (notification) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _NotificationCard(
                  notification: notification,
                  isRead: state.isNotificationRead(notification),
                  onTap: () async {
                    await state.markNotificationRead(notification.id);
                    if (context.mounted) {
                      await _showNotificationSheet(context, notification);
                    }
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showNotificationSheet(
    BuildContext context,
    AppNotification notification,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.blueSoft,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.notifications_active_outlined,
                        color: AppColors.blue,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        notification.title,
                        style: Theme.of(sheetContext).textTheme.titleLarge
                            ?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  notification.message,
                  style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                        height: 1.55,
                      ),
                ),
                const SizedBox(height: 14),
                Text(
                  <String>[
                    notification.category,
                    if (notification.createdAt != null)
                      formatDateTime(notification.createdAt!),
                  ].join(' · '),
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.isRead,
    required this.onTap,
  });

  final AppNotification notification;
  final bool isRead;
  final VoidCallback onTap;

  IconData get _icon {
    switch (notification.category.toLowerCase()) {
      case 'schedule':
        return Icons.calendar_month_outlined;
      case 'reports':
        return Icons.campaign_outlined;
      case 'fares':
        return Icons.payments_outlined;
      case 'account':
        return Icons.person_outline_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isRead ? AppColors.surface : AppColors.blueSoft.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isRead
                  ? AppColors.border
                  : AppColors.blue.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isRead ? AppColors.surfaceMuted : AppColors.blueSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  _icon,
                  size: 19,
                  color: isRead ? AppColors.textMuted : AppColors.blue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            notification.title,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                              fontWeight:
                                  isRead ? FontWeight.w600 : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.text,
                          ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      <String>[
                        notification.category,
                        if (notification.createdAt != null)
                          formatRelative(notification.createdAt!),
                      ].join(' · '),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 10.5,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

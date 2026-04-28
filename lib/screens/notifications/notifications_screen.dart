import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/notification_provider.dart';
import '../../models/notification_model.dart';
import '../../core/utils/formatters.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Notifications'),
        actions: [
          if (prov.unreadCount > 0)
            TextButton(
              onPressed: prov.markAllAsRead,
              child: Text('Tout lire',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.primary,
                      fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : prov.notifications.isEmpty
              ? const EmptyState(
                  emoji: '🔔',
                  title: 'Aucune notification',
                  subtitle: 'Vous êtes à jour !',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: prov.notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final n = prov.notifications[i];
                    return _NotifCard(
                      notif: n,
                      onTap: () => prov.markAsRead(n.id),
                      onDismiss: () => prov.delete(n.id),
                    );
                  },
                ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final NotificationModel notif;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotifCard(
      {required this.notif, required this.onTap, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final color = _typeColor(notif.type);
    final emoji = _typeEmoji(notif.type);

    return Dismissible(
      key: Key(notif.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: notif.isRead ? AppColors.surface : color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: notif.isRead ? AppColors.border : color.withValues(alpha: 0.25),
              width: notif.isRead ? 1 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(notif.title,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: notif.isRead
                                      ? FontWeight.w500
                                      : FontWeight.bold,
                                  color: AppColors.textPrimary)),
                        ),
                        if (!notif.isRead)
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                                color: color, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(notif.message,
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textSecondary,
                            height: 1.4),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(AppFormatters.timeAgo(notif.createdAt),
                        style: GoogleFonts.poppins(
                            fontSize: 10, color: AppColors.textDisabled)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _typeColor(NotificationType t) {
    switch (t) {
      case NotificationType.transaction: return AppColors.primary;
      case NotificationType.goal:        return AppColors.info;
      case NotificationType.savings:     return AppColors.primaryDark;
      case NotificationType.investment:  return AppColors.investOrange;
      case NotificationType.tontine:     return AppColors.secondary;
      case NotificationType.security:    return AppColors.error;
      case NotificationType.promotion:   return AppColors.success;
      case NotificationType.system:      return AppColors.textSecondary;
    }
  }

  String _typeEmoji(NotificationType t) {
    switch (t) {
      case NotificationType.transaction: return '💸';
      case NotificationType.goal:        return '🎯';
      case NotificationType.savings:     return '💰';
      case NotificationType.investment:  return '📈';
      case NotificationType.tontine:     return '🤝';
      case NotificationType.security:    return '🔐';
      case NotificationType.promotion:   return '🎁';
      case NotificationType.system:      return '⚙️';
    }
  }
}

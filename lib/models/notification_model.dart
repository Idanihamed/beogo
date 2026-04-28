import 'package:equatable/equatable.dart';

enum NotificationType { transaction, goal, savings, investment, tontine, system, security, promotion }
enum NotificationPriority { low, normal, high, urgent }

class NotificationModel extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final NotificationPriority priority;
  final bool isRead;
  final DateTime? readAt;
  final String? actionUrl;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.priority = NotificationPriority.normal,
    this.isRead = false,
    this.readAt,
    this.actionUrl,
    required this.createdAt,
  });

  String get typeEmoji {
    switch (type) {
      case NotificationType.transaction: return '💰';
      case NotificationType.goal: return '🎯';
      case NotificationType.savings: return '💚';
      case NotificationType.investment: return '📈';
      case NotificationType.tontine: return '🤝';
      case NotificationType.system: return '🔔';
      case NotificationType.security: return '🔒';
      case NotificationType.promotion: return '🎁';
    }
  }

  /// Alias for message field
  String get body => message;

  NotificationModel copyWith({bool? isRead, DateTime? readAt}) => NotificationModel(
        id: id,
        userId: userId,
        title: title,
        message: message,
        type: type,
        priority: priority,
        isRead: isRead ?? this.isRead,
        readAt: readAt ?? this.readAt,
        actionUrl: actionUrl,
        createdAt: createdAt,
      );

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        type: NotificationType.values.firstWhere(
          (e) => e.name == (json['type']?.toLowerCase() ?? 'system'),
          orElse: () => NotificationType.system,
        ),
        priority: NotificationPriority.values.firstWhere(
          (e) => e.name == (json['priority']?.toLowerCase() ?? 'normal'),
          orElse: () => NotificationPriority.normal,
        ),
        isRead: json['isRead'] as bool? ?? false,
        readAt: json['readAt'] != null ? DateTime.parse(json['readAt'] as String) : null,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  List<Object?> get props => [id, isRead];
}

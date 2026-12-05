import 'json_utils.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    this.category = 'General',
    this.createdAt,
    this.readAt,
  });

  final int id;
  final String title;
  final String message;
  final String category;
  final DateTime? createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: asInt(json['id']),
      title: asString(json['title'], fallback: 'Notification'),
      message: asString(json['message'] ?? json['body']),
      category: asString(json['category'], fallback: 'General'),
      createdAt: asDateTime(json['created_at']),
      readAt: asDateTime(json['read_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'message': message,
      'category': category,
      'created_at': createdAt?.toIso8601String(),
      'read_at': readAt?.toIso8601String(),
    };
  }

  AppNotification copyWith({DateTime? readAt}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      category: category,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
    );
  }
}

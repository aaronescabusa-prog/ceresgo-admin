import 'json_utils.dart';

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    this.publishedAt,
    this.expiresAt,
    this.status = 'published',
  });

  final int id;
  final String title;
  final String body;
  final String audience;
  final DateTime? publishedAt;
  final DateTime? expiresAt;
  final String status;

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: asInt(json['id']),
      title: asString(json['title'], fallback: 'Untitled announcement'),
      body: asString(json['body'] ?? json['content']),
      audience: asString(
        json['audience'] ?? json['target_role'],
        fallback: 'All users',
      ),
      publishedAt: asDateTime(json['published_at'] ?? json['publish_at']),
      expiresAt: asDateTime(json['expires_at']),
      status: asString(json['status'], fallback: 'published'),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'body': body,
      'audience': audience,
      'published_at': publishedAt?.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
      'status': status,
    };
  }

  bool isVisibleOn(DateTime date) {
    if (status.toLowerCase() != 'published') {
      return false;
    }
    if (publishedAt != null && publishedAt!.isAfter(date)) {
      return false;
    }
    if (expiresAt != null && expiresAt!.isBefore(date)) {
      return false;
    }
    return true;
  }
}

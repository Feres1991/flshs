import 'package:flutter/material.dart';
import 'package:my_school/theme/app_colors.dart';

class NotificationModel {
  final String id;
  final String type;
  final String title;
  final String message;
  final String url;
  final String entity;
  final int entityId;
  final MetaModel? meta;
  final DateTime createdAt;
  final String timeAgo;
  DateTime? readAt;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.url,
    required this.entity,
    required this.entityId,
    required this.meta,
    required this.readAt,
    required this.createdAt,
    required this.timeAgo,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      type: json['type'],
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      url: json['url'] ?? '',
      entity: json['entity'] ?? '',
      entityId: json['entity_id'] ?? 0,
      meta: MetaModel.fromJson(json['meta'] ?? {}),
      readAt: json['read_at'] != null ? DateTime.tryParse(json['read_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
      timeAgo: json['time_ago'] ?? '',
    );
  }

  /// Returns `true` if the notification has been read,  determined by whether [readAt] is not null.
  bool get read => readAt != null;
}

/// Notification MetaModel
/// =========================
class MetaModel {
  final String tag;
  final int priority;
  final DateTime? expiresAt;

  const MetaModel({required this.tag, required this.priority, this.expiresAt});

  factory MetaModel.fromJson(Map<String, dynamic> json) {
    return MetaModel(
      tag: (json['tag'] ?? '').toString(),
      priority: int.tryParse((json['priority'] ?? '3').toString()) ?? 3,
      expiresAt: json['expires_at'] != null ? DateTime.tryParse(json['expires_at'].toString()) : null,
    );
  }

  /// Color based on priority (1 = high, 5 = low)
  Color get color => switch (priority) {
        1 => Colors.blue.shade900, // Highest priority (darkest, most intense)
        2 => Colors.blue.shade700, // Very important
        3 => Colors.blue.shade500, // Normal (balanced blue)
        4 => Colors.blue.shade300, // Low priority
        5 => Colors.blue.shade100, // Lowest priority (very subtle)
        _ => AppColors.bg, // fallback/default
      };
}

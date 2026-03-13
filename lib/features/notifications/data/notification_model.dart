// lib/features/notifications/data/notification_model.dart
import 'package:flutter/material.dart'; // ⭐ AGREGAR ESTA LÍNEA

class Notification {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool? enabled;
  final String userId;
  final String title;
  final String message;
  final bool read;
  final String? taskId;
  final String? taskTitle;
  final String type; // TASK_ASSIGNED, TASK_UPDATED, etc.
  final String? actionBy;

  Notification({
    required this.id,
    this.createdAt,
    this.updatedAt,
    this.enabled,
    required this.userId,
    required this.title,
    required this.message,
    required this.read,
    this.taskId,
    this.taskTitle,
    required this.type,
    this.actionBy,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
      enabled: json['enabled'],
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      read: json['read'] ?? false,
      taskId: json['taskId'],
      taskTitle: json['taskTitle'],
      type: json['type'] ?? 'TASK_ASSIGNED',
      actionBy: json['actionBy'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'enabled': enabled,
      'userId': userId,
      'title': title,
      'message': message,
      'read': read,
      'taskId': taskId,
      'taskTitle': taskTitle,
      'type': type,
      'actionBy': actionBy,
    };
  }

  // Helper para obtener ícono según tipo
  IconData get icon {
    switch (type) {
      case 'TASK_ASSIGNED':
        return Icons.assignment_ind;
      case 'TASK_UPDATED':
        return Icons.edit;
      case 'TASK_COMPLETED':
        return Icons.check_circle;
      case 'TASK_DELETED':
        return Icons.delete;
      case 'TASK_COMMENT':
        return Icons.comment;
      default:
        return Icons.notifications;
    }
  }

  // Helper para obtener color según tipo
  Color get color {
    switch (type) {
      case 'TASK_ASSIGNED':
        return Colors.blue;
      case 'TASK_UPDATED':
        return Colors.orange;
      case 'TASK_COMPLETED':
        return Colors.green;
      case 'TASK_DELETED':
        return Colors.red;
      case 'TASK_COMMENT':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}

class NotificationResponse {
  final int status;
  final String? message;
  final String? type;
  final dynamic data;
  final List<String>? errors;

  NotificationResponse({
    required this.status,
    this.message,
    this.type,
    this.data,
    this.errors,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      status: json['status'] ?? 0,
      message: json['message'],
      type: json['type'],
      data: json['data'],
      errors: json['errors'] != null
          ? List<String>.from(json['errors'])
          : null,
    );
  }

  bool get isSuccess => status == 200;
}
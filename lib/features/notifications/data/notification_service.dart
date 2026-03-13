// lib/features/notifications/data/notification_service.dart

import 'dart:convert';
import '../../../core/utils/http_client.dart';
import 'notification_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final HttpClient _httpClient = HttpClient();

  /// GET /notifications/user/{userId} - Obtener todas las notificaciones
  Future<List<Notification>> getAllNotifications(String userId) async {
    try {
      final response = await _httpClient.get('/notifications/user/$userId');
      final data = json.decode(response.body);

      if (data['status'] == 200 && data['data'] != null) {
        return (data['data'] as List)
            .map((n) => Notification.fromJson(n))
            .toList();
      } else {
        throw Exception(data['message'] ?? 'Error al obtener notificaciones');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// GET /notifications/user/{userId}/unread - Obtener notificaciones no leídas
  Future<List<Notification>> getUnreadNotifications(String userId) async {
    try {
      final response = await _httpClient.get('/notifications/user/$userId/unread');
      final data = json.decode(response.body);

      if (data['status'] == 200 && data['data'] != null) {
        return (data['data'] as List)
            .map((n) => Notification.fromJson(n))
            .toList();
      } else {
        throw Exception(data['message'] ?? 'Error al obtener notificaciones');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// GET /notifications/user/{userId}/unread/count - Contador de no leídas
  Future<int> getUnreadCount(String userId) async {
    try {
      final response = await _httpClient.get('/notifications/user/$userId/unread/count');
      final data = json.decode(response.body);

      if (data['status'] == 200 && data['data'] != null) {
        return data['data'] as int;
      } else {
        return 0;
      }
    } catch (e) {
      return 0;
    }
  }

  /// PATCH /notifications/{id}/read - Marcar como leída
  Future<Notification> markAsRead(String notificationId) async {
    try {
      final response = await _httpClient.patch('/notifications/$notificationId/read', {});
      final data = json.decode(response.body);

      if (data['status'] == 200) {
        return Notification.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Error al marcar notificación');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// PATCH /notifications/user/{userId}/read-all - Marcar todas como leídas
  Future<void> markAllAsRead(String userId) async {
    try {
      final response = await _httpClient.patch('/notifications/user/$userId/read-all', {});
      final data = json.decode(response.body);

      if (data['status'] != 200) {
        throw Exception(data['message'] ?? 'Error al marcar todas como leídas');
      }
    } catch (e) {
      rethrow;
    }
  }
}
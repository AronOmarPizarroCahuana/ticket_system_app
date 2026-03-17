// lib/core/constants/api_constants.dart

/// Constantes de configuración de la API
class ApiConstants {
  // Constructor privado para evitar instanciación
  ApiConstants._();

  /// URL base del backend (HTTP) - Para API REST
  static const String baseUrl = 'http://192.168.137.1:8080/api';

  /// ⚠️ NOTA: No necesitamos wsUrl separada para SockJS
  /// El servicio construye la URL automáticamente desde baseUrl

  /// Endpoints - Auth
  static const String loginEndpoint = '/auth/login';
  static const String getMeEndpoint = '/auth/me';

  /// Endpoints - Users
  static String getUserEndpoint(String userId) => '/users/$userId';
  static String updateUserEndpoint(String userId) => '/users/$userId';
  static String changePasswordEndpoint(String userId) =>
      '/users/$userId/password';
  static String uploadPhotoEndpoint(String userId) => '/users/$userId/photo';
  static String deletePhotoEndpoint(String userId) => '/users/$userId/photo';
  static const String completionsEndpoint = '/task-completions';

  /// Endpoints - Notifications
  static String getAllNotificationsEndpoint(String userId) =>
      '/notifications/user/$userId';
  static String getUnreadNotificationsEndpoint(String userId) =>
      '/notifications/user/$userId/unread';
  static String getUnreadCountEndpoint(String userId) =>
      '/notifications/user/$userId/unread/count';
  static String markAsReadEndpoint(String notificationId) =>
      '/notifications/$notificationId/read';
  static String markAllAsReadEndpoint(String userId) =>
      '/notifications/user/$userId/read-all';

  /// Destinos STOMP WebSocket
  static const String stompNotificationsDestination =
      '/user/queue/notifications';
  static const String stompBoardUpdatesDestination = '/topic/board-updates';

  /// Headers comunes
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Headers con autenticación
  static Map<String, String> headersWithAuth(String token) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };

  /// Headers para multipart (foto)
  static Map<String, String> multipartHeadersWithAuth(String token) => {
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };

  /// Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// Claves de almacenamiento
  static const String tokenKey = 'jwt_token';
  static const String emailKey = 'saved_email';
  static const String userIdKey = 'user_id';
}

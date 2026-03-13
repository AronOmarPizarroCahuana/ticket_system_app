/// Modelo de request para el login
class LoginRequest {
  final String email;
  final String password;
  final bool rememberMe;

  LoginRequest({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  /// Convertir a JSON para enviar al backend
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'rememberMe': rememberMe,
    };
  }
}

/// Modelo de respuesta del login
class LoginResponse {
  final int status;
  final String message;
  final String type;
  final LoginData? data;
  final List<String> errors;

  LoginResponse({
    required this.status,
    required this.message,
    required this.type,
    this.data,
    this.errors = const [],
  });

  /// Crear desde JSON del backend
  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      status: json['status'] as int? ?? -1,
      message: json['message'] as String? ?? 'Error desconocido',
      type: json['type'] as String? ?? 'error',
      data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
      errors: json['errors'] != null
          ? List<String>.from(json['errors'] as List)
          : [],
    );
  }

  /// Verificar si el login fue exitoso
  bool get isSuccess => status == 200 && data != null;
}

/// Datos del usuario autenticado
class LoginData {
  final String token;

  LoginData({required this.token});

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      token: json['token'] as String? ?? '',
    );
  }
}
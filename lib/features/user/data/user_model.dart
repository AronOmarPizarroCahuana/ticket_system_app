/// Modelo de usuario
class User {
  final String id;
  final String name;
  final String lastName;
  final String email;
  final String? position;
  final String? photo;
  final String? username;
  final List<String> roles;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool enabled;

  User({
    required this.id,
    required this.name,
    required this.lastName,
    required this.email,
    this.position,
    this.photo,
    this.username,
    this.roles = const [],
    this.createdAt,
    this.updatedAt,
    this.enabled = true,
  });

  /// Nombre completo
  String get fullName => '$name $lastName';

  /// Iniciales para avatar
  String get initials {
    final firstInitial = name.isNotEmpty ? name[0].toUpperCase() : '';
    final lastInitial = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$firstInitial$lastInitial';
  }

  /// URL de la foto (alias para compatibilidad)
  String? get photoUrl => photo;

  /// Cargo (alias para compatibilidad)
  String? get cargo => position;

  /// Teléfono (no viene en tu API, lo dejamos opcional)
  String? get telefono => null;

  /// Crear desde JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      position: json['position'] as String?,
      photo: json['photo'] as String?,
      username: json['username'] as String?,
      roles: json['roles'] != null
          ? List<String>.from(json['roles'] as List)
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  /// Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lastName': lastName,
      'email': email,
      'position': position,
      'photo': photo,
      'username': username,
      'roles': roles,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'enabled': enabled,
    };
  }

  /// Copiar con nuevos valores
  User copyWith({
    String? id,
    String? name,
    String? lastName,
    String? email,
    String? position,
    String? photo,
    String? username,
    List<String>? roles,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? enabled,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      position: position ?? this.position,
      photo: photo ?? this.photo,
      username: username ?? this.username,
      roles: roles ?? this.roles,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      enabled: enabled ?? this.enabled,
    );
  }
}

/// Respuesta genérica de la API
class ApiResponse<T> {
  final int status;
  final String message;
  final String type;
  final T? data;
  final List<String>? errors;

  ApiResponse({
    required this.status,
    required this.message,
    required this.type,
    this.data,
    this.errors,
  });

  bool get isSuccess => status == 200;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse<T>(
      status: json['status'] as int? ?? -1,
      message: json['message'] as String? ?? 'Error desconocido',
      type: json['type'] as String? ?? 'error',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : null,
      errors: json['errors'] != null
          ? List<String>.from(json['errors'] as List)
          : null,
    );
  }
}
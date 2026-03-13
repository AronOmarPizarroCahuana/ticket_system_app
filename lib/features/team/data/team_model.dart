/// Modelo de miembro del equipo
class TeamMember {
  final String id;
  final String username;
  final String name;
  final String lastName;
  final String email;
  final String? post;
  final String? photo;
  final List<String> roles;

  TeamMember({
    required this.id,
    required this.username,
    required this.name,
    required this.lastName,
    required this.email,
    this.post,
    this.photo,
    required this.roles,
  });

  String get fullName => '$name $lastName';
  String get initials => '${name[0]}${lastName[0]}'.toUpperCase();

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      name: json['name'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      post: json['post'],
      photo: json['photo'],
      roles: List<String>.from(json['roles'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'lastName': lastName,
      'email': email,
      'post': post,
      'photo': photo,
      'roles': roles,
    };
  }
}

/// Equipo agrupado por rol
class TeamByRole {
  final String role;
  final List<TeamMember> members;

  TeamByRole({
    required this.role,
    required this.members,
  });

  factory TeamByRole.fromJson(Map<String, dynamic> json) {
    return TeamByRole(
      role: json['role'] ?? '',
      members: (json['members'] as List<dynamic>?)
              ?.map((m) => TeamMember.fromJson(m))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'members': members.map((m) => m.toJson()).toList(),
    };
  }
}

/// Respuesta de la API para equipo
class TeamResponse {
  final int status;
  final String message;
  final String type;
  final List<TeamByRole>? data;
  final List<String>? errors;

  TeamResponse({
    required this.status,
    required this.message,
    required this.type,
    this.data,
    this.errors,
  });

  bool get isSuccess => status == 200;

  factory TeamResponse.fromJson(Map<String, dynamic> json) {
    return TeamResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      type: json['type'] ?? '',
      data: (json['data'] as List<dynamic>?)
          ?.map((item) => TeamByRole.fromJson(item))
          .toList(),
      errors: json['errors'] != null
          ? List<String>.from(json['errors'])
          : null,
    );
  }
}
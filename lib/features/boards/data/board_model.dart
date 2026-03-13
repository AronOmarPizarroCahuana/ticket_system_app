// lib/features/boards/data/board_model.dart

class Board {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool? enabled;
  final String title;
  final String? createdBy;
  final String? status;
  List<Task>? tasks; // ← QUITAR 'final' para hacerlo mutable

  Board({
    required this.id,
    this.createdAt,
    this.updatedAt,
    this.enabled,
    required this.title,
    this.createdBy,
    this.status,
    this.tasks,
  });

  factory Board.fromJson(Map<String, dynamic> json) {
    return Board(
      id: json['id'] ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.tryParse(json['createdAt']) 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.tryParse(json['updatedAt']) 
          : null,
      enabled: json['enabled'],
      title: json['title'] ?? '',
      createdBy: json['createdBy'],
      status: json['status'],
      tasks: json['tasks'] != null
          ? (json['tasks'] as List).map((t) => Task.fromJson(t)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'enabled': enabled,
      'title': title,
      'createdBy': createdBy,
      'status': status,
      'tasks': tasks?.map((t) => t.toJson()).toList(),
    };
  }
}

class Task {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool? enabled;
  final String title;
  final String? description;
  final List<String>? assignedTo;
  final List<AssignedUser>? assignedUsers;
  final String? priority;
  final DateTime? dueDate;
  final String? latitude;
  final String? longitude;
  final String boardId;
  final String? status;
  final int? position;

  Task({
    required this.id,
    this.createdAt,
    this.updatedAt,
    this.enabled,
    required this.title,
    this.description,
    this.assignedTo,
    this.assignedUsers,
    this.priority,
    this.dueDate,
    this.latitude,
    this.longitude,
    required this.boardId,
    this.status,
    this.position,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.tryParse(json['createdAt']) 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.tryParse(json['updatedAt']) 
          : null,
      enabled: json['enabled'],
      title: json['title'] ?? '',
      description: json['description'],
      assignedTo: json['assignedTo'] != null
          ? List<String>.from(json['assignedTo'])
          : null,
      assignedUsers: json['assignedUsers'] != null
          ? (json['assignedUsers'] as List)
              .map((u) => AssignedUser.fromJson(u))
              .toList()
          : null,
      priority: json['priority'],
      dueDate: json['dueDate'] != null 
          ? DateTime.tryParse(json['dueDate']) 
          : null,
      latitude: json['latitude'],
      longitude: json['longitude'],
      boardId: json['boardId'] ?? '',
      status: json['status'],
      position: json['position'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'enabled': enabled,
      'title': title,
      'description': description,
      'assignedTo': assignedTo,
      'assignedUsers': assignedUsers?.map((u) => u.toJson()).toList(),
      'priority': priority,
      'dueDate': dueDate?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'boardId': boardId,
      'status': status,
      'position': position,
    };
  }
}

class AssignedUser {
  final String id;
  final String? name;
  final String? lastName;
  final String? email;
  final String? photo;
  final String? position;

  AssignedUser({
    required this.id,
    this.name,
    this.lastName,
    this.email,
    this.photo,
    this.position,
  });

  factory AssignedUser.fromJson(Map<String, dynamic> json) {
    return AssignedUser(
      id: json['id'] ?? '',
      name: json['name'],
      lastName: json['lastName'],
      email: json['email'],
      photo: json['photo'],
      position: json['position'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lastName': lastName,
      'email': email,
      'photo': photo,
      'position': position,
    };
  }

  String get fullName => '${name ?? ''} ${lastName ?? ''}'.trim();
  String get initials {
    final n = name?.isNotEmpty == true ? name![0] : '';
    final l = lastName?.isNotEmpty == true ? lastName![0] : '';
    return '$n$l'.toUpperCase();
  }
}

class BoardResponse {
  final int status;
  final String? message;
  final String? type;
  final dynamic data;
  final List<String>? errors;

  BoardResponse({
    required this.status,
    this.message,
    this.type,
    this.data,
    this.errors,
  });

  factory BoardResponse.fromJson(Map<String, dynamic> json) {
    return BoardResponse(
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
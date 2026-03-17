// lib/features/task_completions/data/task_completion_model.dart

class TaskCompletion {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool? enabled;
  final String taskId;
  final String boardId;
  final String? completedBy;
  final String? completedByName;
  final String? description;
  final String? notes;
  final List<String>? imageUrls;
  final DateTime? completedAt;

  TaskCompletion({
    required this.id,
    this.createdAt,
    this.updatedAt,
    this.enabled,
    required this.taskId,
    required this.boardId,
    this.completedBy,
    this.completedByName,
    this.description,
    this.notes,
    this.imageUrls,
    this.completedAt,
  });

  factory TaskCompletion.fromJson(Map<String, dynamic> json) {
    return TaskCompletion(
      id: json['id'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
      enabled: json['enabled'],
      taskId: json['taskId'] ?? '',
      boardId: json['boardId'] ?? '',
      completedBy: json['completedBy'],
      completedByName: json['completedByName'],
      description: json['description'],
      notes: json['notes'],
      imageUrls: json['imageUrls'] != null
          ? List<String>.from(json['imageUrls'])
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'enabled': enabled,
      'taskId': taskId,
      'boardId': boardId,
      'completedBy': completedBy,
      'completedByName': completedByName,
      'description': description,
      'notes': notes,
      'imageUrls': imageUrls,
      'completedAt': completedAt?.toIso8601String(),
    };
  }
}

class TaskCompletionRequest {
  final String taskId;
  final String boardId;
  final String? description;
  final String? notes;
  final List<String>? imageUrls;
  final DateTime? completedAt;

  TaskCompletionRequest({
    required this.taskId,
    required this.boardId,
    this.description,
    this.notes,
    this.imageUrls,
    this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'taskId': taskId,
      'boardId': boardId,
      if (description != null && description!.isNotEmpty)
        'description': description,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      if (imageUrls != null && imageUrls!.isNotEmpty) 'imageUrls': imageUrls,
      'completedAt': (completedAt ?? DateTime.now()).toIso8601String(),
    };
  }
}
// lib/features/tasks/data/task_service.dart

import 'dart:convert';
import '../../../core/utils/http_client.dart';
import '../../boards/data/board_model.dart';

class TaskService {
  static final TaskService _instance = TaskService._internal();
  factory TaskService() => _instance;
  TaskService._internal();

  final HttpClient _httpClient = HttpClient();

  /// PATCH /tasks/{id} - Actualizar una tarea
  Future<Task> updateTask(String taskId, Map<String, dynamic> updates) async {
  try {
    print('📤 [TaskService] updateTask() INICIADO');
    print('   Task ID: $taskId');
    print('   Updates completos: $updates');
    print('   assignedUserIds específicamente: ${updates['assignedUserIds']}');
    
    final response = await _httpClient.patch('/tasks/$taskId', updates);
    
    print('📡 [TaskService] Response status: ${response.statusCode}');
    print('📡 [TaskService] Response body: ${response.body}');
    
    final data = json.decode(response.body);
    
    print('📊 [TaskService] Data parseado: $data');
    
    if (data['status'] == 200) {
      print('✅ [TaskService] Tarea actualizada correctamente');
      
      final task = Task.fromJson(data['data']);
      
      print('📋 [TaskService] Task.assignedUsers después de parsear:');
      if (task.assignedUsers != null) {
        for (var user in task.assignedUsers!) {
          print('   👤 ${user.fullName} (${user.id})');
        }
      } else {
        print('   ⚠️  assignedUsers es NULL');
      }
      
      return task;
    } else {
      print('❌ [TaskService] Error del backend: ${data['message']}');
      throw Exception(data['message'] ?? 'Error al actualizar tarea');
    }
  } catch (e) {
    print('❌ [TaskService] Excepción: $e');
    rethrow;
  }
}

  /// PATCH /tasks/{id}/move - Mover tarea entre estados
  Future<Task> moveTask({
    required String taskId,
    required String fromBoardId,
    required String toBoardId,
    required int newIndex,
  }) async {
    try {
      final response = await _httpClient.patch('/tasks/$taskId/move', {
        'fromBoardId': fromBoardId,
        'toBoardId': toBoardId,
        'newIndex': newIndex,
      });
      
      final data = json.decode(response.body);
      
      if (data['status'] == 200) {
        return Task.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Error al mover tarea');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// POST /tasks - Crear una nueva tarea
  Future<Task> createTask(Map<String, dynamic> taskData) async {
    try {
      final response = await _httpClient.post('/tasks', taskData);
      final data = json.decode(response.body);
      
      if (data['status'] == 200) {
        return Task.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Error al crear tarea');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// DELETE /tasks/{id} - Eliminar una tarea
  Future<void> deleteTask(String taskId) async {
    try {
      final response = await _httpClient.delete('/tasks/$taskId');
      final data = json.decode(response.body);
      
      if (data['status'] != 200) {
        throw Exception(data['message'] ?? 'Error al eliminar tarea');
      }
    } catch (e) {
      rethrow;
    }
  }
}
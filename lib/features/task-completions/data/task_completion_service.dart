// lib/features/task_completions/data/task_completion_service.dart

import 'dart:convert';
import '../../../core/utils/http_client.dart';
import 'task_completion_model.dart';

class TaskCompletionService {
  static final TaskCompletionService _instance =
      TaskCompletionService._internal();
  factory TaskCompletionService() => _instance;
  TaskCompletionService._internal();

  final HttpClient _httpClient = HttpClient();

  /// POST /api/task-completions — Registrar completación con evidencias
  Future<TaskCompletion> registerCompletion(
    TaskCompletionRequest request,
  ) async {
    try {
      print('📤 [TaskCompletionService] registerCompletion() INICIADO');
      print('   taskId: ${request.taskId}');
      print('   boardId: ${request.boardId}');

      final response = await _httpClient.post(
        '/task-completions',
        request.toJson(),
      );

      print('📡 [TaskCompletionService] Response status: ${response.statusCode}');
      print('📡 [TaskCompletionService] Response body: ${response.body}');

      final data = json.decode(response.body);

if (data['status'] == 200 || data['status'] == 201) {
        print('✅ [TaskCompletionService] Completación registrada correctamente');
        return TaskCompletion.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Error al registrar completación');
      }
    } catch (e) {
      print('❌ [TaskCompletionService] Excepción: $e');
      rethrow;
    }
  }

  /// GET /api/task-completions/task/{taskId}
  Future<List<TaskCompletion>> getCompletionsByTask(String taskId) async {
    try {
      final response = await _httpClient.get('/task-completions/task/$taskId');
      final data = json.decode(response.body);

if (data['status'] == 200 || data['status'] == 201) {
        final list = data['data'] as List;
        return list.map((e) => TaskCompletion.fromJson(e)).toList();
      } else {
        throw Exception(data['message'] ?? 'Error al obtener completaciones');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// GET /api/task-completions/board/{boardId}
  Future<List<TaskCompletion>> getCompletionsByBoard(String boardId) async {
    try {
      final response =
          await _httpClient.get('/task-completions/board/$boardId');
      final data = json.decode(response.body);

if (data['status'] == 200 || data['status'] == 201) {
        final list = data['data'] as List;
        return list.map((e) => TaskCompletion.fromJson(e)).toList();
      } else {
        throw Exception(data['message'] ?? 'Error al obtener completaciones');
      }
    } catch (e) {
      rethrow;
    }
  }
}
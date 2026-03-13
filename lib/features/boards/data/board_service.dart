// lib/features/boards/data/board_service.dart

import 'dart:convert';
import '../../../core/utils/http_client.dart';
import 'board_model.dart';

class BoardService {
  static final BoardService _instance = BoardService._internal();
  factory BoardService() => _instance;
  BoardService._internal();

  final HttpClient _httpClient = HttpClient();

  // Obtener todos los tableros sin tareas
  Future<List<Board>> getBoards() async {
    try {
      final response = await _httpClient.get('/boards');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final boardResponse = BoardResponse.fromJson(jsonData);

        if (boardResponse.isSuccess && boardResponse.data != null) {
          return (boardResponse.data as List)
              .map((board) => Board.fromJson(board))
              .toList();
        } else {
          throw Exception(boardResponse.message);
        }
      } else {
        throw Exception('Error al obtener tableros: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al conectar con el servidor: $e');
    }
  }

  // Obtener todos los tableros con sus tareas
  Future<List<Board>> getBoardsWithTasks() async {
    try {
      final response = await _httpClient.get('/boards/with-tasks');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final boardResponse = BoardResponse.fromJson(jsonData);

        if (boardResponse.isSuccess && boardResponse.data != null) {
          return (boardResponse.data as List)
              .map((board) => Board.fromJson(board))
              .toList();
        } else {
          throw Exception(boardResponse.message);
        }
      } else {
        throw Exception('Error al obtener tableros: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al conectar con el servidor: $e');
    }
  }

  // Obtener un tablero específico con tareas
  Future<Board> getBoardWithTasks(String boardId) async {
    try {
      final response = await _httpClient.get('/boards/$boardId/with-tasks');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final boardResponse = BoardResponse.fromJson(jsonData);

        if (boardResponse.isSuccess && boardResponse.data != null) {
          return Board.fromJson(boardResponse.data);
        } else {
          throw Exception(boardResponse.message);
        }
      } else if (response.statusCode == 404) {
        throw Exception('Tablero no encontrado');
      } else {
        throw Exception('Error al obtener tablero: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al conectar con el servidor: $e');
    }
  }

  // Crear un nuevo tablero
  Future<Board> createBoard(String title) async {
    try {
      final response = await _httpClient.post('/boards', {
        'title': title,
      });

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        final boardResponse = BoardResponse.fromJson(jsonData);

        if (boardResponse.isSuccess && boardResponse.data != null) {
          return Board.fromJson(boardResponse.data);
        } else {
          throw Exception(boardResponse.message);
        }
      } else if (response.statusCode == 409) {
        throw Exception('Ya existe un tablero con ese título');
      } else {
        throw Exception('Error al crear tablero: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al conectar con el servidor: $e');
    }
  }

  // Actualizar un tablero
  Future<Board> updateBoard(String boardId, String title) async {
    try {
      final response = await _httpClient.put('/boards/$boardId', {
        'title': title,
      });

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final boardResponse = BoardResponse.fromJson(jsonData);

        if (boardResponse.isSuccess && boardResponse.data != null) {
          return Board.fromJson(boardResponse.data);
        } else {
          throw Exception(boardResponse.message);
        }
      } else if (response.statusCode == 404) {
        throw Exception('Tablero no encontrado');
      } else if (response.statusCode == 409) {
        throw Exception('Ya existe un tablero con ese título');
      } else {
        throw Exception('Error al actualizar tablero: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al conectar con el servidor: $e');
    }
  }

  // Eliminar un tablero (soft delete)
  Future<void> deleteBoard(String boardId) async {
    try {
      final response = await _httpClient.delete('/boards/$boardId');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final boardResponse = BoardResponse.fromJson(jsonData);

        if (!boardResponse.isSuccess) {
          throw Exception(boardResponse.message);
        }
      } else if (response.statusCode == 404) {
        throw Exception('Tablero no encontrado');
      } else {
        throw Exception('Error al eliminar tablero: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al conectar con el servidor: $e');
    }
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/utils/http_client.dart';
import '../../../core/constants/api_constants.dart';
import 'user_model.dart';

/// Servicio para manejar operaciones de usuario
class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  final _httpClient = HttpClient();

  /// Obtener datos del usuario autenticado
  Future<User> getMe() async {
    try {
      final response = await _httpClient.get(ApiConstants.getMeEndpoint);

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      final apiResponse = ApiResponse<User>.fromJson(
        jsonResponse,
        (data) => User.fromJson(data as Map<String, dynamic>),
      );

      if (apiResponse.isSuccess && apiResponse.data != null) {
        return apiResponse.data!;
      } else {
        throw Exception(apiResponse.message);
      }
    } catch (e) {
      throw Exception('Error al obtener perfil: $e');
    }
  }

  /// Obtener todos los usuarios (NUEVO)
  Future<List<User>> getUsers() async {
    try {
      final response = await _httpClient.get('/users');

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      
      if (jsonResponse['status'] == 200 && jsonResponse['data'] != null) {
          final List<dynamic> usersJson = jsonResponse['data'] as List<dynamic>;
        return usersJson
            .map((json) => User.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(jsonResponse['message'] ?? 'Error al obtener usuarios');
      }
    } catch (e) {
      throw Exception('Error al obtener usuarios: $e');
    }
  }

  /// Obtener usuario por ID
  Future<User> getUserById(String userId) async {
    try {
      final response = await _httpClient.get(
        ApiConstants.getUserEndpoint(userId),
      );

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      final apiResponse = ApiResponse<User>.fromJson(
        jsonResponse,
        (data) => User.fromJson(data as Map<String, dynamic>),
      );

      if (apiResponse.isSuccess && apiResponse.data != null) {
        return apiResponse.data!;
      } else {
        throw Exception(apiResponse.message);
      }
    } catch (e) {
      throw Exception('Error al obtener usuario: $e');
    }
  }

  /// Actualizar información del usuario
  Future<User> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      final response = await _httpClient.put(
        ApiConstants.updateUserEndpoint(userId),
        updates,
      );

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      final apiResponse = ApiResponse<User>.fromJson(
        jsonResponse,
        (data) => User.fromJson(data as Map<String, dynamic>),
      );

      if (apiResponse.isSuccess && apiResponse.data != null) {
        return apiResponse.data!;
      } else {
        throw Exception(apiResponse.message);
      }
    } catch (e) {
      throw Exception('Error al actualizar usuario: $e');
    }
  }

  /// Cambiar contraseña
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _httpClient.put(
        ApiConstants.changePasswordEndpoint(userId),
        {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      final apiResponse = ApiResponse.fromJson(jsonResponse, null);

      if (!apiResponse.isSuccess) {
        throw Exception(apiResponse.message);
      }
    } catch (e) {
      throw Exception('Error al cambiar contraseña: $e');
    }
  }

  /// Subir foto de perfil
  Future<String> uploadPhoto(String userId, String filePath) async {
    try {
      final streamedResponse = await _httpClient.postMultipart(
        ApiConstants.uploadPhotoEndpoint(userId),
        'photo',
        filePath,
      );

      final response = await http.Response.fromStream(streamedResponse);
      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
        jsonResponse,
        (data) => data as Map<String, dynamic>,
      );

      if (apiResponse.isSuccess && apiResponse.data != null) {
        return apiResponse.data!['photo'] as String;
      } else {
        throw Exception(apiResponse.message);
      }
    } catch (e) {
      throw Exception('Error al subir foto: $e');
    }
  }

  /// Eliminar foto de perfil
  Future<void> deletePhoto(String userId) async {
    try {
      final response = await _httpClient.delete(
        ApiConstants.deletePhotoEndpoint(userId),
      );

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      final apiResponse = ApiResponse.fromJson(jsonResponse, null);

      if (!apiResponse.isSuccess) {
        throw Exception(apiResponse.message);
      }
    } catch (e) {
      throw Exception('Error al eliminar foto: $e');
    }
  }
}
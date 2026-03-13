// lib/core/utils/http_client.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import 'secure_storage_helper.dart';

/// Cliente HTTP centralizado para manejar peticiones autenticadas
class HttpClient {
  static final HttpClient _instance = HttpClient._internal();
  factory HttpClient() => _instance;
  HttpClient._internal();

  final _storage = SecureStorageHelper();

  /// Obtener token del almacenamiento
  Future<String> _getToken() async {
    final token = await _storage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No hay sesión activa');
    }
    return token;
  }

  /// GET autenticado
  Future<http.Response> get(String endpoint) async {
    try {
      final token = await _getToken();
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');

      final response = await http
          .get(
            url,
            headers: ApiConstants.headersWithAuth(token),
          )
          .timeout(ApiConstants.connectionTimeout);

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// POST autenticado
  Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final token = await _getToken();
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');

      final response = await http
          .post(
            url,
            headers: ApiConstants.headersWithAuth(token),
            body: jsonEncode(body),
          )
          .timeout(ApiConstants.connectionTimeout);

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// PUT autenticado
  Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final token = await _getToken();
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');

      final response = await http
          .put(
            url,
            headers: ApiConstants.headersWithAuth(token),
            body: jsonEncode(body),
          )
          .timeout(ApiConstants.connectionTimeout);

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// PATCH autenticado
  Future<http.Response> patch(String endpoint, Map<String, dynamic> body) async {
    try {
      final token = await _getToken();
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');

      final response = await http
          .patch(
            url,
            headers: ApiConstants.headersWithAuth(token),
            body: jsonEncode(body),
          )
          .timeout(ApiConstants.connectionTimeout);

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// DELETE autenticado
  Future<http.Response> delete(String endpoint) async {
    try {
      final token = await _getToken();
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');

      final response = await http
          .delete(
            url,
            headers: ApiConstants.headersWithAuth(token),
          )
          .timeout(ApiConstants.connectionTimeout);

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// POST multipart (para subir archivos)
  Future<http.StreamedResponse> postMultipart(
    String endpoint,
    String fieldName,
    String filePath,
  ) async {
    try {
      final token = await _getToken();
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');

      final request = http.MultipartRequest('POST', url);
      request.headers.addAll(ApiConstants.multipartHeadersWithAuth(token));
      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));

      return await request.send();
    } catch (e) {
      rethrow;
    }
  }
}
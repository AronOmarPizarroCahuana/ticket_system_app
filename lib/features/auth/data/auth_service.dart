import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/secure_storage_helper.dart';
import 'login_model.dart';

/// Servicio para manejar la autenticación
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final _storage = SecureStorageHelper();

  /// Realizar login
  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}');

      final response = await http
          .post(
            url,
            headers: ApiConstants.headers,
            body: jsonEncode(request.toJson()),
          )
          .timeout(ApiConstants.connectionTimeout);

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      final loginResponse = LoginResponse.fromJson(jsonResponse);

      if (loginResponse.status == 200) {
        return loginResponse;
      } else {
        throw Exception(loginResponse.message);
      }
    } on http.ClientException catch (e) {
      throw Exception('Error de conexión: ${e.message}');
    } on FormatException catch (e) {
      throw Exception('Error al procesar respuesta del servidor: $e');
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado: $e');
    }
  }

  /// Cerrar sesión
  Future<void> logout() async {
    await _storage.clearAll();
  }
}
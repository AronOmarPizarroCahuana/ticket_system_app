import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';

/// Helper para manejar almacenamiento seguro de datos sensibles
class SecureStorageHelper {
  // Instancia singleton
  static final SecureStorageHelper _instance = SecureStorageHelper._internal();
  factory SecureStorageHelper() => _instance;
  SecureStorageHelper._internal();

  // Configuración de Flutter Secure Storage
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  /// Guardar token JWT
  Future<void> saveToken(String token) async {
    try {
      await _storage.write(key: ApiConstants.tokenKey, value: token);
    } catch (e) {
      throw Exception('Error al guardar token: $e');
    }
  }

  /// Obtener token JWT
  Future<String?> getToken() async {
    try {
      return await _storage.read(key: ApiConstants.tokenKey);
    } catch (e) {
      throw Exception('Error al leer token: $e');
    }
  }

  /// Guardar email (si remember me está activo)
  Future<void> saveEmail(String email) async {
    try {
      await _storage.write(key: ApiConstants.emailKey, value: email);
    } catch (e) {
      throw Exception('Error al guardar email: $e');
    }
  }

  /// Obtener email guardado
  Future<String?> getSavedEmail() async {
    try {
      return await _storage.read(key: ApiConstants.emailKey);
    } catch (e) {
      throw Exception('Error al leer email: $e');
    }
  }

  /// Eliminar token (logout)
  Future<void> deleteToken() async {
    try {
      await _storage.delete(key: ApiConstants.tokenKey);
    } catch (e) {
      throw Exception('Error al eliminar token: $e');
    }
  }

  /// Eliminar email guardado
  Future<void> deleteEmail() async {
    try {
      await _storage.delete(key: ApiConstants.emailKey);
    } catch (e) {
      throw Exception('Error al eliminar email: $e');
    }
  }

  /// Limpiar todo el almacenamiento
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      throw Exception('Error al limpiar almacenamiento: $e');
    }
  }
}
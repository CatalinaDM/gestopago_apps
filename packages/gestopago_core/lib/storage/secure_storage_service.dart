import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageService {
  static const String _tokenKey = 'gp_jwt_token';
  static const String _userSessionKey = 'gp_user_session';
  static const String _plataformaKey = 'gp_plataforma';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  /// Guarda el token JWT de forma segura
  Future<void> saveToken(String token) async {
    try {
      if (kIsWeb) {
        // En Web, SharedPreferences o SecureStorageWeb
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
      } else {
        await _secureStorage.write(key: _tokenKey, value: token);
      }
    } catch (e) {
      debugPrint('Error guardando token: $e');
    }
  }

  /// Recupera el token JWT
  Future<String?> getToken() async {
    try {
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString(_tokenKey);
      } else {
        return await _secureStorage.read(key: _tokenKey);
      }
    } catch (e) {
      debugPrint('Error leyendo token: $e');
      return null;
    }
  }

  /// Guarda los datos de la sesión del usuario
  Future<void> saveUserSession(String sessionJson) async {
    try {
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userSessionKey, sessionJson);
      } else {
        await _secureStorage.write(key: _userSessionKey, value: sessionJson);
      }
    } catch (e) {
      debugPrint('Error guardando sesión: $e');
    }
  }

  /// Recupera la sesión del usuario
  Future<String?> getUserSession() async {
    try {
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString(_userSessionKey);
      } else {
        return await _secureStorage.read(key: _userSessionKey);
      }
    } catch (e) {
      debugPrint('Error leyendo sesión: $e');
      return null;
    }
  }

  /// Guarda la plataforma activa (WEB o MOVIL)
  Future<void> savePlataforma(String plataforma) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_plataformaKey, plataforma);
  }

  Future<String> getPlataforma(String defaultPlataforma) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_plataformaKey) ?? defaultPlataforma;
  }

  /// Limpia credenciales y tokens al cerrar sesión
  Future<void> clearAll() async {
    try {
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_tokenKey);
        await prefs.remove(_userSessionKey);
      } else {
        await _secureStorage.deleteAll();
      }
    } catch (e) {
      debugPrint('Error limpiando almacenamiento: $e');
    }
  }
}


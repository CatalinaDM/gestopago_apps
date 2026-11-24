import 'package:dio/dio.dart';
import '../config/api_constants.dart';
import '../models/auth/login_request.dart';
import '../models/auth/login_response.dart';
import '../models/auth/verificar_2fa_request.dart';
import '../models/cliente/cliente_registro_request.dart';
import '../network/api_client.dart';

class AuthRepository {
  final ApiClient apiClient;

  AuthRepository({required this.apiClient});

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.login,
        data: request.toJson(),
      );
      return LoginResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        throw Exception(data['mensaje'] ?? 'Error al iniciar sesión');
      }
      throw Exception('Error de conexión con el servidor: ${e.message}');
    }
  }

  Future<LoginResponse> verificar2fa(Verificar2faRequest request) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.verificar2fa,
        data: request.toJson(),
      );
      return LoginResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        throw Exception(data['mensaje'] ?? 'Código 2FA incorrecto o expirado');
      }
      throw Exception('Error al validar código 2FA: ${e.message}');
    }
  }

  Future<LoginResponse> reenviar2fa(String correo, String plataforma) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.reenviar2fa,
        data: {
          'correo': correo,
          'plataforma': plataforma,
        },
      );
      return LoginResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        throw Exception(data['mensaje'] ?? 'Error al reenviar código 2FA');
      }
      throw Exception('Error al conectar para reenviar 2FA: ${e.message}');
    }
  }

  Future<void> logout() async {
    try {
      await apiClient.dio.post(ApiConstants.logout, data: {});
    } catch (_) {
      // Ignorar error al cerrar sesión
    }
  }

  Future<Map<String, dynamic>> registrarCliente(ClienteRegistroRequest request) async {
    try {
      final response = await apiClient.dio.post(
        '/clientes',
        data: request.toJson(),
      );
      return (response.data is Map<String, dynamic>)
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        throw Exception(data['mensaje'] ?? 'Error al registrar cliente');
      }
      throw Exception('Error de conexión al registrar: ${e.message}');
    }
  }

  Future<bool> verificarEstadoSesion() async {
    try {
      final response = await apiClient.dio.post(ApiConstants.estadoSesion, data: {});
      if (response.data is Map) {
        return response.data['sesionActiva'] == true;
      }
      return true;
    } catch (_) {
      return true;
    }
  }
}


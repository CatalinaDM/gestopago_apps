import 'package:dio/dio.dart';
import '../config/api_constants.dart';
import '../models/cliente/cliente_actualiza_request.dart';
import '../models/cliente/cliente_perfil.dart';
import '../models/cliente/pagina_clientes.dart';
import '../models/cuenta/cuenta.dart';
import '../models/usuario/usuario_detalle.dart';
import '../network/api_client.dart';

class AdminRepository {
  final ApiClient apiClient;

  AdminRepository({required this.apiClient});

  Future<PaginaClientes> consultarClientes(ClienteConsultaFiltro filtro) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.consultarClientes,
        data: filtro.toJson(),
      );
      if (response.data is Map<String, dynamic>) {
        return PaginaClientes.fromJson(response.data as Map<String, dynamic>);
      }
      return PaginaClientes.empty();
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al consultar clientes' : e.message);
    }
  }

  Future<String> cambiarEstadoCliente({
    required int clienteId,
    required String accion, // 'BAJA' o 'REACTIVAR'
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.cambiarEstadoCliente,
        data: {
          'datos': {
            'id': clienteId,
            'accion': accion,
          }
        },
      );
      final data = response.data;
      return data is Map
          ? (data['mensaje']?.toString() ?? 'Estado de cliente actualizado')
          : 'Estado de cliente actualizado';
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al cambiar estado del cliente' : e.message);
    }
  }

  Future<ClientePerfil> actualizarCliente(ClienteActualizaRequest request) async {
    try {
      final response = await apiClient.dio.put(
        ApiConstants.clientes,
        data: request.toJson(),
      );
      return ClientePerfil.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al actualizar cliente' : e.message);
    }
  }

  Future<List<Cuenta>> obtenerCuentasActivas() async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.cuentasActivas,
        data: {},
      );
      if (response.data is List) {
        return (response.data as List)
            .map((e) => Cuenta.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al obtener cuentas activas' : e.message);
    }
  }

  Future<Cuenta> consultarCuenta(String numeroCuenta) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.consultarCuenta,
        data: {
          'datos': {'numeroCuenta': numeroCuenta.trim()}
        },
      );
      return Cuenta.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al consultar la cuenta' : e.message);
    }
  }

  Future<double> consultarSaldo(String numeroCuenta) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.consultarSaldo,
        data: {
          'datos': {'numeroCuenta': numeroCuenta.trim()}
        },
      );
      final data = response.data;
      if (data is Map && data['saldo'] != null) {
        final v = data['saldo'];
        return v is num ? v.toDouble() : (double.tryParse(v.toString()) ?? 0.0);
      }
      return 0.0;
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al consultar saldo' : e.message);
    }
  }

  Future<Map<String, dynamic>> depositarCuenta({
    required String numeroCuenta,
    required double monto,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.depositarCuenta,
        data: {
          'datos': {
            'numeroCuenta': numeroCuenta.trim(),
            'monto': monto,
          }
        },
      );
      return response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al depositar saldo' : e.message);
    }
  }

  Future<Cuenta> cambiarEstadoCuenta({
    required String numeroCuenta,
    required bool activo,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.cambiarEstadoCuenta,
        data: {
          'datos': {
            'numeroCuenta': numeroCuenta.trim(),
            'activo': activo,
          }
        },
      );
      return Cuenta.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al cambiar estado de la cuenta' : e.message);
    }
  }

  Future<UsuarioDetalle> consultarUsuarioPorId(int usuarioId) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.consultarUsuario,
        data: {
          'datos': {'id': usuarioId}
        },
      );
      return UsuarioDetalle.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al consultar usuario' : e.message);
    }
  }

  Future<String> desbloquearUsuario(int usuarioId) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.desbloquearUsuario,
        data: {
          'datos': {'id': usuarioId}
        },
      );
      final data = response.data;
      return data is Map
          ? (data['mensaje']?.toString() ?? 'Usuario desbloqueado exitosamente')
          : 'Usuario desbloqueado exitosamente';
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al desbloquear usuario' : e.message);
    }
  }
}

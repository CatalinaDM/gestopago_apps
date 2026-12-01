import 'package:dio/dio.dart';
import '../config/api_constants.dart';
import '../models/cliente/cliente_actualiza_request.dart';
import '../models/cliente/cliente_perfil.dart';
import '../models/cuenta/cuenta.dart';
import '../models/pago/comprobante_pago.dart';
import '../models/pago/historial_compra.dart';
import '../models/pago/realizar_pago_request.dart';
import '../models/usuario/estado_nip.dart';
import '../network/api_client.dart';

class PagoRepository {
  final ApiClient apiClient;

  PagoRepository({required this.apiClient});

  Future<ComprobantePago> realizarPago(
    RealizarPagoRequest request, {
    String? nombreServicio,
    String? nombreProducto,
    String? leyenda,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.realizarPago,
        data: request.toJson(),
      );
      return ComprobantePago.fromJson(response.data as Map<String, dynamic>)
          .conLeyendaFallback(leyenda);
    } on DioException catch (e) {
      final bool esSinConexion = e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.response == null;

      if (esSinConexion) {
        return ComprobantePago(
          upc: 'SIN-CONEXION',
          estado: 'RECHAZADA',
          mensaje: 'Sin conexión a internet. No fue posible comunicarse con el servidor para completar la operación.',
          monto: request.monto,
          totalCobrado: request.monto,
          servicio: nombreServicio,
          producto: nombreProducto,
          numeroCuenta: request.numeroCuenta,
          telefono: request.telefono,
          referencia: request.referencia,
          leyenda: leyenda,
        );
      }

      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final codigo = data['codigo']?.toString();
        final mensaje = data['mensaje']?.toString() ?? 'No fue posible procesar el pago.';

        if (e.response?.statusCode == 401 && codigo == 'AUTH-009') {
          throw Exception(mensaje);
        }

        if (data.containsKey('idTransaccion') || data.containsKey('upc') || data.containsKey('estado') || codigo == '50') {
          return ComprobantePago.fromJson(data).conLeyendaFallback(leyenda);
        }

        if (codigo == 'PAGO-504') {
          return ComprobantePago(
            upc: 'EN_REVISION',
            estado: 'EN_REVISION',
            mensaje: mensaje,
            monto: request.monto,
            totalCobrado: request.monto,
            servicio: nombreServicio,
            producto: nombreProducto,
            numeroCuenta: request.numeroCuenta,
            telefono: request.telefono,
            referencia: request.referencia,
            leyenda: leyenda,
          );
        }

        return ComprobantePago(
          upc: (codigo != null && codigo.isNotEmpty) ? codigo : 'RECHAZADA',
          estado: 'RECHAZADA',
          mensaje: mensaje,
          monto: request.monto,
          totalCobrado: request.monto,
          servicio: nombreServicio,
          producto: nombreProducto,
          numeroCuenta: request.numeroCuenta,
          telefono: request.telefono,
          referencia: request.referencia,
          leyenda: leyenda,
        );
      }

      return ComprobantePago(
        upc: 'ERROR-RED',
        estado: 'RECHAZADA',
        mensaje: 'No fue posible completar la operación por un problema de comunicación con el servidor.',
        monto: request.monto,
        totalCobrado: request.monto,
        servicio: nombreServicio,
        producto: nombreProducto,
        numeroCuenta: request.numeroCuenta,
        telefono: request.telefono,
        referencia: request.referencia,
        leyenda: leyenda,
      );
    }
  }

  Future<List<HistorialCompra>> obtenerHistorialCompras() async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.historialCompras,
        data: {},
      );
      if (response.data is List) {
        return (response.data as List)
            .map((item) => HistorialCompra.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Error al obtener historial: ${e.response?.data?['mensaje'] ?? e.message}');
    }
  }

  Future<HistorialCompra> obtenerDetalleCompra(int idTransaccion) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.detalleCompra,
        data: {
          'datos': {
            'idTransaccion': idTransaccion,
          }
        },
      );
      return HistorialCompra.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception('Error al obtener detalle: ${e.response?.data?['mensaje'] ?? e.message}');
    }
  }

  Future<List<Cuenta>> obtenerMisCuentas() async {
    try {
      final response = await apiClient.dio.get(ApiConstants.misCuentas);
      if (response.data is List) {
        return (response.data as List)
            .map((item) => Cuenta.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<ClientePerfil?> obtenerMiPerfil() async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.miPerfil,
        data: {},
      );
      if (response.data is Map<String, dynamic>) {
        return ClientePerfil.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      final data = e.response?.data;
      // Si el usuario es Admin sin cliente asociado (AUTH-005), retornamos null sin error fatal
      if (data is Map && data['codigo']?.toString() == 'AUTH-005') {
        return null;
      }
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al consultar perfil' : e.message);
    }
  }

  Future<EstadoNip> obtenerEstadoNip() async {
    try {
      final response = await apiClient.dio.get(ApiConstants.estadoNip);
      return EstadoNip.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al consultar estado del NIP' : e.message);
    }
  }

  Future<String> configurarNip({
    required String nipNuevo,
    required String confirmarNip,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.configurarNip,
        data: {
          'datos': {
            'nipNuevo': nipNuevo,
            'confirmarNip': confirmarNip,
          }
        },
      );
      final data = response.data;
      return data is Map ? (data['mensaje']?.toString() ?? 'NIP creado correctamente') : 'NIP creado correctamente';
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al crear el NIP' : e.message);
    }
  }

  Future<String> actualizarNip({
    required String nipActual,
    required String nipNuevo,
    required String confirmarNip,
  }) async {
    try {
      final response = await apiClient.dio.put(
        ApiConstants.actualizarNip,
        data: {
          'datos': {
            'nipActual': nipActual,
            'nipNuevo': nipNuevo,
            'confirmarNip': confirmarNip,
          }
        },
      );
      final data = response.data;
      return data is Map ? (data['mensaje']?.toString() ?? 'NIP actualizado correctamente') : 'NIP actualizado correctamente';
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al modificar el NIP' : e.message);
    }
  }

  Future<String> actualizarPassword({
    required int usuarioId,
    required String passwordActual,
    required String passwordNuevo,
  }) async {
    try {
      final response = await apiClient.dio.put(
        ApiConstants.actualizarPassword,
        data: {
          'datos': {
            'id': usuarioId,
            'passwordActual': passwordActual,
            'passwordNuevo': passwordNuevo,
          }
        },
      );
      final data = response.data;
      return data is Map ? (data['mensaje']?.toString() ?? 'Contraseña actualizada') : 'Contraseña actualizada';
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al cambiar contraseña' : e.message);
    }
  }

  Future<ClientePerfil> actualizarMiPerfil(ClienteActualizaRequest request) async {
    try {
      final response = await apiClient.dio.put(
        ApiConstants.clientes,
        data: request.toJson(),
      );
      return ClientePerfil.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al actualizar información' : e.message);
    }
  }

  Future<String> depositarCuenta({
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
      final data = response.data;
      return data is Map
          ? (data['mensaje']?.toString() ?? 'Depósito aplicado exitosamente')
          : 'Depósito aplicado exitosamente';
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al depositar en cuenta' : e.message);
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
}


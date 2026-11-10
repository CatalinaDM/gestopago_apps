import 'package:dio/dio.dart';
import '../config/api_constants.dart';
import '../models/cuenta/cuenta.dart';
import '../models/pago/autorizacion_nip_response.dart';
import '../models/pago/comprobante_pago.dart';
import '../models/pago/historial_compra.dart';
import '../models/pago/realizar_pago_request.dart';
import '../network/api_client.dart';

class PagoRepository {
  final ApiClient apiClient;

  PagoRepository({required this.apiClient});

  Future<AutorizacionNipResponse> solicitarNipParaPago({
    required String numeroCuenta,
    required double monto,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.autorizarNip,
        data: {
          'datos': {
            'numeroCuenta': numeroCuenta,
            'monto': monto,
          }
        },
      );
      return AutorizacionNipResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(data is Map ? data['mensaje'] ?? 'Error al solicitar NIP' : e.message);
    }
  }

  Future<ComprobantePago> realizarPago(RealizarPagoRequest request) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.realizarPago,
        data: request.toJson(),
      );
      return ComprobantePago.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final codigo = data['codigo']?.toString();
        final mensaje = data['mensaje']?.toString() ?? 'Error al procesar el pago';
        
        // Mapeo específico según los códigos del backend
        if (codigo == '50') {
          // Rechazo del proveedor
          return ComprobantePago(
            upc: 'RECHAZO',
            estado: 'RECHAZADA',
            mensaje: mensaje,
            monto: request.monto,
          );
        } else if (codigo == 'PAGO-504') {
          // Timeout / En revisión
          return ComprobantePago(
            upc: 'EN_REVISION',
            estado: 'EN_REVISION',
            mensaje: mensaje,
            monto: request.monto,
          );
        }
        throw Exception(mensaje);
      }
      throw Exception('Error de comunicación: ${e.message}');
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
}


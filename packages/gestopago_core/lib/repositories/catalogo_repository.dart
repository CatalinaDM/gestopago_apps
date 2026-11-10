import 'package:dio/dio.dart';
import '../config/api_constants.dart';
import '../models/catalogo/categoria.dart';
import '../models/catalogo/producto.dart';
import '../models/catalogo/servicio.dart';
import '../models/catalogo/servicio_logo.dart';
import '../network/api_client.dart';

class CatalogoRepository {
  final ApiClient apiClient;

  CatalogoRepository({required this.apiClient});

  Future<List<Categoria>> obtenerCategorias() async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.catalogoCategorias,
        data: {},
      );
      if (response.data is List) {
        return (response.data as List)
            .map((item) => Categoria.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Error al obtener categorías: ${e.response?.data?['mensaje'] ?? e.message}');
    }
  }

  Future<List<Servicio>> obtenerServiciosPorCategoria(int idCatTipoServicio) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.catalogoServicios,
        data: {
          'datos': {
            'idCatTipoServicio': idCatTipoServicio,
          }
        },
      );
      if (response.data is List) {
        return (response.data as List)
            .map((item) => Servicio.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Error al obtener servicios: ${e.response?.data?['mensaje'] ?? e.message}');
    }
  }

  Future<List<Producto>> obtenerProductosPorServicio(int idServicio) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.catalogoProductos,
        data: {
          'datos': {
            'idServicio': idServicio,
          }
        },
      );
      if (response.data is List) {
        return (response.data as List)
            .map((item) => Producto.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Error al obtener productos: ${e.response?.data?['mensaje'] ?? e.message}');
    }
  }

  Future<ServicioLogo> obtenerLogoServicio(int idServicio) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.catalogoServicioLogo,
        data: {
          'datos': {
            'idServicio': idServicio,
          }
        },
      );
      return ServicioLogo.fromJson(response.data as Map<String, dynamic>);
    } catch (_) {
      return ServicioLogo(idServicio: idServicio, formato: 'png', imagenBase64: '', dataUri: '');
    }
  }
}


import 'dart:convert';
import 'package:dio/dio.dart';

class CountryService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 4),
      receiveTimeout: const Duration(seconds: 4),
    ),
  );

  static List<String>? _paisesCache;

  /// Catálogo inicial con los países más comunes en español (México al inicio)
  static const List<String> paisesIniciales = [
    'México',
    'Estados Unidos',
    'Canadá',
    'España',
    'Argentina',
    'Bolivia',
    'Brasil',
    'Chile',
    'Colombia',
    'Costa Rica',
    'Cuba',
    'Ecuador',
    'El Salvador',
    'Guatemala',
    'Honduras',
    'Nicaragua',
    'Panamá',
    'Paraguay',
    'Perú',
    'Puerto Rico',
    'República Dominicana',
    'Uruguay',
    'Venezuela',
    'Alemania',
    'Francia',
    'Italia',
    'Reino Unido',
    'Japón',
    'China',
  ];

  /// Obtiene la lista completa de países en español desde la API pública de países.
  /// Si hay error de red o timeout, retorna de inmediato el catálogo inicial.
  static Future<List<String>> obtenerPaises() async {
    if (_paisesCache != null && _paisesCache!.isNotEmpty) {
      return _paisesCache!;
    }

    try {
      const url =
          'https://raw.githubusercontent.com/umpirsky/country-list/master/data/es/country.json';
      final response = await _dio.get(url);

      if (response.statusCode == 200 && response.data != null) {
        dynamic rawData = response.data;
        if (rawData is String) {
          rawData = jsonDecode(rawData);
        }

        if (rawData is Map) {
          final List<String> lista = [];
          for (final val in rawData.values) {
            final nombre = val?.toString().trim() ?? '';
            if (nombre.isNotEmpty && !lista.contains(nombre)) {
              lista.add(nombre);
            }
          }

          // Ordenar alfabéticamente
          lista.sort((a, b) => a.compareTo(b));

          // Asegurar que México esté al inicio por conveniencia del usuario local
          if (lista.remove('México')) {
            lista.insert(0, 'México');
          }

          _paisesCache = lista;
          return lista;
        }
      }
    } catch (_) {
      // Fallback silencioso en caso de error de red
    }

    _paisesCache = List<String>.from(paisesIniciales);
    return _paisesCache!;
  }
}

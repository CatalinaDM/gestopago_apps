import 'package:dio/dio.dart';

class OccupationService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 4),
      receiveTimeout: const Duration(seconds: 4),
    ),
  );

  static const List<String> ocupacionesFrecuentes = [
    'Empleado del sector privado',
    'Empleado del sector público',
    'Profesionista independiente',
    'Comerciante / Negocio propio',
    'Docente / Profesor',
    'Ingeniero de software / TI',
    'Ingeniero / Técnico especializado',
    'Médico / Profesional de la salud',
    'Contador / Administrador',
    'Abogado / Asesor legal',
    'Estudiante',
    'Jubilado / Pensionado',
    'Hogar / Labores domésticas',
  ];

  /// Busca ocupaciones en la API de ESCO (Comisión Europea) en español.
  /// Si la búsqueda no arroja resultados o falla la red, recurre al catálogo frecuente local.
  static Future<List<String>> buscarOcupaciones(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return ocupacionesFrecuentes;
    }

    try {
      final url =
          'https://ec.europa.eu/esco/api/suggest2?language=es&text=${Uri.encodeComponent(cleanQuery)}&type=occupation&limit=12';
      final response = await _dio.get(url);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        final results = data['_embedded']?['results'] as List<dynamic>?;

        if (results != null && results.isNotEmpty) {
          final titulos = <String>[];
          for (final item in results) {
            String title = item['title']?.toString().trim() ?? '';
            if (title.isNotEmpty) {
              // Capitalizar primera letra para presentación limpia
              title = title[0].toUpperCase() + title.substring(1);
              if (!titulos.contains(title)) {
                titulos.add(title);
              }
            }
          }
          if (titulos.isNotEmpty) {
            return titulos;
          }
        }
      }
    } catch (_) {
      // Fallback silencioso en caso de error de red o timeout
    }

    // Fallback: filtrado local sobre ocupaciones frecuentes
    return ocupacionesFrecuentes
        .where((o) => o.toLowerCase().contains(cleanQuery.toLowerCase()))
        .toList();
  }
}

import 'package:dio/dio.dart';

class PostalCodeInfo {
  final String codigoPostal;
  final String pais;
  final String estado;
  final String municipio;
  final List<String> municipios;
  final List<String> colonias;

  const PostalCodeInfo({
    required this.codigoPostal,
    required this.pais,
    required this.estado,
    required this.municipio,
    this.municipios = const [],
    required this.colonias,
  });
}

class PostalCodeService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 7),
      receiveTimeout: const Duration(seconds: 7),
    ),
  );

  static const List<String> estadosMexico = [
    'Aguascalientes',
    'Baja California',
    'Baja California Sur',
    'Campeche',
    'Chiapas',
    'Chihuahua',
    'Ciudad de México',
    'Coahuila',
    'Colima',
    'Durango',
    'Estado de México',
    'Guanajuato',
    'Guerrero',
    'Hidalgo',
    'Jalisco',
    'Michoacán',
    'Morelos',
    'Nayarit',
    'Nuevo León',
    'Oaxaca',
    'Puebla',
    'Querétaro',
    'Quintana Roo',
    'San Luis Potosí',
    'Sinaloa',
    'Sonora',
    'Tabasco',
    'Tamaulipas',
    'Tlaxcala',
    'Veracruz',
    'Yucatán',
    'Zacatecas',
  ];

  static const Map<String, List<String>> municipiosPorEstado = {
    'Aguascalientes': [
      'Aguascalientes', 'Asientos', 'Calvillo', 'Cosío', 'Jesús María',
      'Pabellón de Arteaga', 'Rincón de Romos', 'San José de Gracia',
      'Tepezalá', 'El Llano', 'San Francisco de los Romo'
    ],
    'Baja California': [
      'Tijuana', 'Mexicali', 'Ensenada', 'Tecate', 'Playas de Rosarito',
      'San Quintín', 'San Felipe'
    ],
    'Baja California Sur': [
      'La Paz', 'Los Cabos', 'Comondú', 'Loreto', 'Mulegé'
    ],
    'Campeche': [
      'Campeche', 'Carmen', 'Champotón', 'Escárcega', 'Calkiní',
      'Hecelchakán', 'Hopelchén', 'Palizada', 'Tenabo', 'Candelaria',
      'Calakmul', 'Seybaplaya', 'Dzitbalché'
    ],
    'Chiapas': [
      'Tuxtla Gutiérrez', 'Tapachula', 'San Cristóbal de las Casas',
      'Comitán de Domínguez', 'Palenque', 'Chiapa de Corzo', 'Ocosingo',
      'Tonalá', 'Villaflores', 'Arriaga'
    ],
    'Chihuahua': [
      'Juárez', 'Chihuahua', 'Cuauhtémoc', 'Delicias', 'Hidalgo del Parral',
      'Nuevo Casas Grandes', 'Camargo', 'Meoqui', 'Guachochi', 'Ojinaga'
    ],
    'Ciudad de México': [
      'Álvaro Obregón', 'Azcapotzalco', 'Benito Juárez', 'Coyoacán',
      'Cuajimalpa de Morelos', 'Cuauhtémoc', 'Gustavo A. Madero', 'Iztacalco',
      'Iztapalapa', 'La Magdalena Contreras', 'Miguel Hidalgo', 'Milpa Alta',
      'Tláhuac', 'Tlalpan', 'Venustiano Carranza', 'Xochimilco'
    ],
    'Coahuila': [
      'Saltillo', 'Torreón', 'Monclova', 'Piedras Negras', 'Ramos Arizpe',
      'Acuña', 'Matamoros', 'Frontera', 'San Pedro', 'Sabinas', 'Parras', 'Múzquiz'
    ],
    'Colima': [
      'Colima', 'Manzanillo', 'Villa de Álvarez', 'Tecomán', 'Armería',
      'Comala', 'Coquimatlán', 'Cuauhtémoc', 'Ixtlahuacán', 'Minatitlán'
    ],
    'Durango': [
      'Durango', 'Gómez Palacio', 'Lerdo', 'Pueblo Nuevo',
      'Santiago Papasquiaro', 'Guadalupe Victoria', 'Canatlán', 'Cuencamé'
    ],
    'Estado de México': [
      'Toluca', 'Naucalpan de Juárez', 'Tlalnepantla de Baz', 'Ecatepec de Morelos',
      'Nezahualcóyotl', 'Huixquilucan', 'Metepec', 'Cuautitlán Izcalli',
      'Chimalhuacán', 'Atizapán de Zaragoza', 'Texcoco', 'Coacalco de Berriozábal',
      'Ixtapaluca', 'Nicolás Romero', 'Tecámac'
    ],
    'Guanajuato': [
      'León', 'Irapuato', 'Celaya', 'Guanajuato', 'Salamanca',
      'San Miguel de Allende', 'Silao de la Victoria', 'Dolores Hidalgo',
      'San Francisco del Rincón', 'Valle de Santiago'
    ],
    'Guerrero': [
      'Acapulco de Juárez', 'Chilpancingo de los Bravo', 'Zihuatanejo de Azueta',
      'Iguala de la Independencia', 'Taxco de Alarcón', 'Chilapa de Álvarez',
      'Tlapa de Comonfort'
    ],
    'Hidalgo': [
      'Pachuca de Soto', 'Mineral de la Reforma', 'Tulancingo de Bravo',
      'Tula de Allende', 'Tizayuca', 'Ixmiquilpan', 'Tepeji del Río de Ocampo',
      'Huejutla de Reyes'
    ],
    'Jalisco': [
      'Guadalajara', 'Zapopan', 'San Pedro Tlaquepaque', 'Tonalá',
      'Tlajomulco de Zúñiga', 'Puerto Vallarta', 'El Salto', 'Lagos de Moreno',
      'Tepatitlán de Morelos', 'Zapotlán el Grande'
    ],
    'Michoacán': [
      'Morelia', 'Uruapan', 'Zamora', 'Lázaro Cárdenas', 'Zitácuaro',
      'Apatzingán', 'Hidalgo', 'La Piedad', 'Pátzcuaro', 'Tarímbaro'
    ],
    'Morelos': [
      'Cuernavaca', 'Jiutepec', 'Cuautla', 'Temixco', 'Emiliano Zapata',
      'Yautepec', 'Xochitepec', 'Jojutla', 'Tepoztlán', 'Yecapixtla'
    ],
    'Nayarit': [
      'Tepic', 'Bahía de Banderas', 'Compostela', 'Santiago Ixcuintla',
      'Xalisco', 'San Blas', 'Tuxpan', 'Ixtlán del Río'
    ],
    'Nuevo León': [
      'Monterrey', 'San Pedro Garza García', 'Guadalupe', 'San Nicolás de los Garza',
      'Apodaca', 'General Escobedo', 'Santa Catarina', 'Juárez', 'García',
      'Cadereyta Jiménez', 'Santiago', 'Linares'
    ],
    'Oaxaca': [
      'Oaxaca de Juárez', 'San Juan Bautista Tuxtepec', 'Salina Cruz',
      'Juchitán de Zaragoza', 'Santa Cruz Xoxocotlán', 'Heroica Ciudad de Huajuapan de León',
      'San Pedro Mixtepec', 'Santa María Huatulco'
    ],
    'Puebla': [
      'Puebla', 'Tehuacán', 'San Martín Texmelucan', 'San Andrés Cholula',
      'San Pedro Cholula', 'Atlixco', 'Teziutlán', 'Amozoc', 'Huauchinango',
      'Cuautlancingo'
    ],
    'Querétaro': [
      'Querétaro', 'San Juan del Río', 'Corregidora', 'El Marqués',
      'Cadereyta de Montes', 'Tequisquiapan', 'Ezequiel Montes', 'Huimilpan',
      'Pedro Escobedo', 'Colón'
    ],
    'Quintana Roo': [
      'Benito Juárez (Cancún)', 'Solidaridad (Playa del Carmen)',
      'Othón P. Blanco (Chetumal)', 'Cozumel', 'Tulum', 'Isla Mujeres',
      'Puerto Morelos', 'Bacalar'
    ],
    'San Luis Potosí': [
      'San Luis Potosí', 'Soledad de Graciano Sánchez', 'Ciudad Valles',
      'Matehuala', 'Rioverde', 'Tamazunchale', 'Cerritos', 'Salinas',
      'Santa María del Río'
    ],
    'Sinaloa': [
      'Culiacán', 'Mazatlán', 'Ahome (Los Mochis)', 'Guasave', 'Navolato',
      'Salvador Alvarado (Guamúchil)', 'Escuinapa', 'El Fuerte'
    ],
    'Sonora': [
      'Hermosillo', 'Cajeme (Ciudad Obregón)', 'Nogales', 'San Luis Río Colorado',
      'Navojoa', 'Guaymas', 'Agua Prieta', 'Caborca', 'Puerto Peñasco'
    ],
    'Tabasco': [
      'Centro (Villahermosa)', 'Cárdenas', 'Comalcalco', 'Huimanguillo',
      'Macuspana', 'Cunduacán', 'Paraíso', 'Tenosique', 'Teapa'
    ],
    'Tamaulipas': [
      'Reynosa', 'Matamoros', 'Nuevo Laredo', 'Ciudad Victoria', 'Tampico',
      'Ciudad Madero', 'Altamira', 'El Mante', 'Río Bravo', 'Valle Hermoso'
    ],
    'Tlaxcala': [
      'Tlaxcala', 'Apizaco', 'Huamantla', 'Chiautempan', 'San Pablo del Monte',
      'Zacatelco', 'Calpulalpan', 'Contla de Juan Cuamatzi'
    ],
    'Veracruz': [
      'Veracruz', 'Xalapa', 'Coatzacoalcos', 'Córdoba', 'Poza Rica de Hidalgo',
      'Minatitlán', 'Boca del Río', 'Orizaba', 'Tuxpan', 'San Andrés Tuxtla',
      'Papantla', 'Cosoleacaque'
    ],
    'Yucatán': [
      'Mérida', 'Kanasín', 'Valladolid', 'Tizimín', 'Umán', 'Progreso',
      'Ticul', 'Tekax', 'Motul', 'Hunucmá'
    ],
    'Zacatecas': [
      'Zacatecas', 'Guadalupe', 'Fresnillo', 'Jerez', 'Río Grande',
      'Sombrerete', 'Calera', 'Ojocaliente', 'Loreto', 'Tlaltenango'
    ],
  };

  static List<String> obtenerMunicipios(String estado) {
    final normalizado = normalizarEstado(estado);
    return municipiosPorEstado[normalizado] ?? [];
  }

  static String normalizarEstado(String estadoApi) {
    final lower = estadoApi.trim().toLowerCase();
    if (lower.contains('distrito federal') || lower.contains('cdmx') || lower.contains('ciudad de mexico') || lower.contains('ciudad de méxico')) {
      return 'Ciudad de México';
    }
    if (lower == 'mexico' || lower == 'méxico' || lower == 'estado de mexico' || lower == 'estado de méxico') {
      return 'Estado de México';
    }
    if (lower.contains('coahuila')) {
      return 'Coahuila';
    }
    if (lower.contains('veracruz')) {
      return 'Veracruz';
    }
    if (lower.contains('nuevo leon') || lower.contains('nuevo león')) {
      return 'Nuevo León';
    }
    if (lower.contains('michoacan') || lower.contains('michoacán')) {
      return 'Michoacán';
    }
    if (lower.contains('san luis') || lower.contains('potosi') || lower.contains('potosí')) {
      return 'San Luis Potosí';
    }
    if (lower.contains('queretaro') || lower.contains('querétaro')) {
      return 'Querétaro';
    }
    if (lower.contains('yucatan') || lower.contains('yucatán')) {
      return 'Yucatán';
    }

    for (final est in estadosMexico) {
      if (est.toLowerCase() == lower) {
        return est;
      }
    }
    return estadoApi.trim();
  }

  static Future<PostalCodeInfo?> consultarCodigoPostal(String cp) async {
    final cleanCp = cp.trim();
    if (cleanCp.length != 5 || !RegExp(r'^\d{5}$').hasMatch(cleanCp)) {
      return null;
    }

    // 1. Fuente principal: API oficial basada en catálogo SEPOMEX (devuelve d_estado, d_mnpio y todas las d_asenta)
    try {
      final response = await _dio.get(
        'https://sepomex.kurenn.dev/api/v1/zip_codes',
        queryParameters: {'zip_code': cleanCp, 'per_page': 100},
      );
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final zipCodes = data['zip_codes'] as List<dynamic>? ?? [];
        if (zipCodes.isNotEmpty) {
          String estado = '';
          final municipios = <String>[];
          final colonias = <String>[];

          for (final item in zipCodes) {
            if (item is! Map) continue;
            final rawEst = item['d_estado']?.toString().trim() ?? '';
            if (estado.isEmpty && rawEst.isNotEmpty) {
              estado = normalizarEstado(rawEst);
            }
            final rawMnpio = item['d_mnpio']?.toString().trim() ?? '';
            if (rawMnpio.isNotEmpty && !municipios.contains(rawMnpio)) {
              municipios.add(rawMnpio);
            }
            final rawAsenta = item['d_asenta']?.toString().trim() ?? '';
            if (rawAsenta.isNotEmpty && !colonias.contains(rawAsenta)) {
              colonias.add(rawAsenta);
            }
          }

          colonias.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

          if (estado.isNotEmpty || municipios.isNotEmpty || colonias.isNotEmpty) {
            return PostalCodeInfo(
              codigoPostal: cleanCp,
              pais: 'México',
              estado: estado,
              municipio: municipios.isNotEmpty ? municipios.first : '',
              municipios: municipios,
              colonias: colonias,
            );
          }
        }
      }
    } catch (_) {
      // Continuar con respaldo si la API SEPOMEX no responde
    }

    // 2. Respaldo secundario: Zippopotam (no provee municipio real, solo estado y colonias)
    try {
      final response = await _dio.get('https://api.zippopotam.us/mx/$cleanCp');
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final places = data['places'] as List<dynamic>? ?? [];
        if (places.isEmpty) return null;

        final rawState = places[0]['state']?.toString() ?? '';
        final estadoNormalizado = normalizarEstado(rawState);
        final colonias = <String>[];

        for (final p in places) {
          final placeName = p['place name']?.toString().trim();
          if (placeName != null && placeName.isNotEmpty && !colonias.contains(placeName)) {
            colonias.add(placeName);
          }
        }
        colonias.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

        return PostalCodeInfo(
          codigoPostal: cleanCp,
          pais: 'México',
          estado: estadoNormalizado,
          municipio: '',
          municipios: obtenerMunicipios(estadoNormalizado),
          colonias: colonias,
        );
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}

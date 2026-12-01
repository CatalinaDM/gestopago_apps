import '../cuenta/cuenta.dart';

class DomicilioPerfil {
  final String? calle;
  final String? numExterior;
  final String? numInterior;
  final String? colonia;
  final String? municipio;
  final String? estado;
  final String? codigoPostal;
  final String? pais;

  DomicilioPerfil({
    this.calle,
    this.numExterior,
    this.numInterior,
    this.colonia,
    this.municipio,
    this.estado,
    this.codigoPostal,
    this.pais,
  });

  String get direccionFormateada {
    final partes = <String>[];
    if (calle != null && calle!.isNotEmpty) {
      var lineaCalle = calle!;
      if (numExterior != null && numExterior!.isNotEmpty) {
        lineaCalle += ' #$numExterior';
      }
      if (numInterior != null && numInterior!.isNotEmpty) {
        lineaCalle += ' Int. $numInterior';
      }
      partes.add(lineaCalle);
    }
    if (colonia != null && colonia!.isNotEmpty) partes.add('Col. $colonia');
    if (codigoPostal != null && codigoPostal!.isNotEmpty) partes.add('C.P. $codigoPostal');
    if (municipio != null && municipio!.isNotEmpty) partes.add(municipio!);
    if (estado != null && estado!.isNotEmpty) partes.add(estado!);
    if (pais != null && pais!.isNotEmpty) partes.add(pais!);
    return partes.isEmpty ? 'No registrado' : partes.join(', ');
  }

  factory DomicilioPerfil.fromJson(Map<String, dynamic> json) {
    return DomicilioPerfil(
      calle: json['calle']?.toString(),
      numExterior: (json['numExterior'] ?? json['numeroExterior'])?.toString(),
      numInterior: (json['numInterior'] ?? json['numeroInterior'])?.toString(),
      colonia: json['colonia']?.toString(),
      municipio: (json['municipio'] ?? json['delegacion'])?.toString(),
      estado: json['estado']?.toString(),
      codigoPostal: json['codigoPostal']?.toString(),
      pais: json['pais']?.toString(),
    );
  }
}

class ClientePerfil {
  final int id;
  final String nombre;
  final String? segundoNombre;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final String nombreCompleto;
  final String? fechaNacimiento;
  final String? curp;
  final String? rfc;
  final String? sexo;
  final String? nacionalidad;
  final String? estadoCivil;
  final String email;
  final String? telefonoMovil;
  final String? telefonoAlternativo;
  final String? ocupacion;
  final String? empresa;
  final double? ingresoMensual;
  final bool activo;
  final DateTime? fechaCreacion;
  final DomicilioPerfil? domicilio;
  final List<Cuenta> cuentas;
  final int? usuarioId;
  final bool? usuarioActivo;
  final int? usuarioIntentosFallidos;

  ClientePerfil({
    required this.id,
    required this.nombre,
    this.segundoNombre,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
    required this.nombreCompleto,
    this.fechaNacimiento,
    this.curp,
    this.rfc,
    this.sexo,
    this.nacionalidad,
    this.estadoCivil,
    required this.email,
    this.telefonoMovil,
    this.telefonoAlternativo,
    this.ocupacion,
    this.empresa,
    this.ingresoMensual,
    required this.activo,
    this.fechaCreacion,
    this.domicilio,
    this.cuentas = const [],
    this.usuarioId,
    this.usuarioActivo,
    this.usuarioIntentosFallidos,
  });

  bool get usuarioBloqueado =>
      usuarioActivo == false || (usuarioIntentosFallidos ?? 0) >= 3;

  String get sexoDescriptivo {
    final s = (sexo ?? '').toUpperCase();
    if (s == 'H') return 'Hombre';
    if (s == 'M') return 'Mujer';
    if (s == 'X') return 'No binario';
    if (s == 'F') return 'Femenino';
    return sexo ?? 'No especificado';
  }

  String get primerNombre {
    final limpio = nombre.trim();
    if (limpio.isEmpty) return '';
    return limpio.split(RegExp(r'\s+')).first;
  }

  String get saludoPersonalizado {
    final pNombre = primerNombre;
    final s = (sexo ?? '').trim().toUpperCase();
    if (s == 'M' || s == 'F') {
      return pNombre.isNotEmpty ? 'Bienvenida, $pNombre' : 'Bienvenida';
    }
    if (s == 'H') {
      return pNombre.isNotEmpty ? 'Bienvenido, $pNombre' : 'Bienvenido';
    }
    return pNombre.isNotEmpty ? 'Hola, $pNombre' : 'Bienvenido(a)';
  }

  factory ClientePerfil.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    final nombre = json['nombre']?.toString() ?? '';
    final segundo = json['segundoNombre']?.toString();
    final paterno = json['apellidoPaterno']?.toString() ?? '';
    final materno = json['apellidoMaterno']?.toString() ?? '';

    final full = (json['nombreCompleto']?.toString().trim().isNotEmpty == true)
        ? json['nombreCompleto'].toString().trim()
        : [nombre, if (segundo != null && segundo.isNotEmpty) segundo, paterno, materno]
            .where((e) => e.isNotEmpty)
            .join(' ');

    final cuentasRaw = json['cuentas'];
    final cuentasList = cuentasRaw is List
        ? cuentasRaw.map((e) => Cuenta.fromJson(e as Map<String, dynamic>)).toList()
        : <Cuenta>[];

    return ClientePerfil(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nombre: nombre,
      segundoNombre: segundo,
      apellidoPaterno: paterno,
      apellidoMaterno: materno,
      nombreCompleto: full,
      fechaNacimiento: json['fechaNacimiento']?.toString(),
      curp: json['curp']?.toString(),
      rfc: json['rfc']?.toString(),
      sexo: json['sexo']?.toString(),
      nacionalidad: json['nacionalidad']?.toString(),
      estadoCivil: json['estadoCivil']?.toString(),
      email: json['email']?.toString() ?? '',
      telefonoMovil: json['telefonoMovil']?.toString(),
      telefonoAlternativo: json['telefonoAlternativo']?.toString(),
      ocupacion: json['ocupacion']?.toString(),
      empresa: json['empresa']?.toString(),
      ingresoMensual: parseDouble(json['ingresoMensual']),
      activo: json['activo'] as bool? ?? true,
      fechaCreacion: json['fechaCreacion'] != null
          ? DateTime.tryParse(json['fechaCreacion'].toString())
          : null,
      domicilio: json['domicilio'] is Map<String, dynamic>
          ? DomicilioPerfil.fromJson(json['domicilio'] as Map<String, dynamic>)
          : null,
      cuentas: cuentasList,
      usuarioId: (json['usuarioId'] as num?)?.toInt(),
      usuarioActivo: json['usuarioActivo'] as bool?,
      usuarioIntentosFallidos: (json['usuarioIntentosFallidos'] as num?)?.toInt(),
    );
  }
}

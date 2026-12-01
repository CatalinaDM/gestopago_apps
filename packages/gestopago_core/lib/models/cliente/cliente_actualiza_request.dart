class ClienteActualizaRequest {
  final int id;
  final String nombre;
  final String? segundoNombre;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final String fechaNacimiento; // YYYY-MM-DD
  final String sexo; // H, M, X
  final String nacionalidad;
  final String estadoCivil;
  final String email;
  final String telefonoMovil;
  final String? telefonoAlternativo;
  final String ocupacion;
  final String empresa;
  final double ingresoMensual;
  final String calle;
  final String numExterior;
  final String? numInterior;
  final String colonia;
  final String municipio;
  final String estado;
  final String codigoPostal;
  final String pais;

  ClienteActualizaRequest({
    required this.id,
    required this.nombre,
    this.segundoNombre,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
    required this.fechaNacimiento,
    required this.sexo,
    required this.nacionalidad,
    required this.estadoCivil,
    required this.email,
    required this.telefonoMovil,
    this.telefonoAlternativo,
    required this.ocupacion,
    required this.empresa,
    required this.ingresoMensual,
    required this.calle,
    required this.numExterior,
    this.numInterior,
    required this.colonia,
    required this.municipio,
    required this.estado,
    required this.codigoPostal,
    required this.pais,
  });

  Map<String, dynamic> toJson() {
    return {
      'datos': {
        'id': id,
        'nombre': nombre.trim(),
        'segundoNombre': (segundoNombre != null && segundoNombre!.trim().isNotEmpty)
            ? segundoNombre!.trim()
            : null,
        'apellidoPaterno': apellidoPaterno.trim(),
        'apellidoMaterno': apellidoMaterno.trim(),
        'fechaNacimiento': fechaNacimiento.trim(),
        'sexo': sexo.trim().toUpperCase(),
        'nacionalidad': nacionalidad.trim(),
        'estadoCivil': estadoCivil.trim(),
        'email': email.trim(),
        'telefonoMovil': telefonoMovil.trim(),
        'telefonoAlternativo': (telefonoAlternativo != null && telefonoAlternativo!.trim().isNotEmpty)
            ? telefonoAlternativo!.trim()
            : '',
        'ocupacion': ocupacion.trim(),
        'empresa': empresa.trim(),
        'ingresoMensual': ingresoMensual,
        'domicilio': {
          'calle': calle.trim(),
          'numExterior': numExterior.trim(),
          'numInterior': (numInterior != null && numInterior!.trim().isNotEmpty)
              ? numInterior!.trim()
              : null,
          'colonia': colonia.trim(),
          'municipio': municipio.trim(),
          'estado': estado.trim(),
          'codigoPostal': codigoPostal.trim(),
          'pais': pais.trim(),
        },
      }
    };
  }
}

class DomicilioData {
  final String calle;
  final String numeroExterior;
  final String? numeroInterior;
  final String colonia;
  final String municipio;
  final String estado;
  final String codigoPostal;
  final String pais;

  const DomicilioData({
    required this.calle,
    required this.numeroExterior,
    this.numeroInterior,
    required this.colonia,
    required this.municipio,
    required this.estado,
    required this.codigoPostal,
    this.pais = 'México',
  });

  Map<String, dynamic> toJson() => {
        'calle': calle,
        'numeroExterior': numeroExterior,
        'numeroInterior': numeroInterior ?? '',
        'colonia': colonia,
        'municipio': municipio,
        'estado': estado,
        'codigoPostal': codigoPostal,
        'pais': pais,
      };
}

class ClienteRegistroRequest {
  final String nombre;
  final String? segundoNombre;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final String fechaNacimiento; // YYYY-MM-DD
  final String curp;
  final String rfc;
  final String sexo; // H, M, X
  final String nacionalidad;
  final String estadoCivil;
  final String email;
  final String telefonoMovil;
  final String? telefonoAlternativo;
  final String ocupacion;
  final String empresa;
  final double ingresoMensual;
  final String password;
  final DomicilioData domicilio;

  const ClienteRegistroRequest({
    required this.nombre,
    this.segundoNombre,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
    required this.fechaNacimiento,
    required this.curp,
    required this.rfc,
    required this.sexo,
    this.nacionalidad = 'Mexicana',
    this.estadoCivil = 'Soltero(a)',
    required this.email,
    required this.telefonoMovil,
    this.telefonoAlternativo,
    required this.ocupacion,
    required this.empresa,
    required this.ingresoMensual,
    required this.password,
    required this.domicilio,
  });

  Map<String, dynamic> toJson() => {
        'datos': {
          'nombre': nombre,
          'segundoNombre': segundoNombre ?? '',
          'apellidoPaterno': apellidoPaterno,
          'apellidoMaterno': apellidoMaterno,
          'fechaNacimiento': fechaNacimiento,
          'curp': curp.toUpperCase(),
          'rfc': rfc.toUpperCase(),
          'sexo': sexo.toUpperCase(),
          'nacionalidad': nacionalidad,
          'estadoCivil': estadoCivil,
          'email': email,
          'telefonoMovil': telefonoMovil,
          'telefonoAlternativo': telefonoAlternativo ?? '',
          'ocupacion': ocupacion,
          'empresa': empresa,
          'ingresoMensual': ingresoMensual,
          'password': password,
          'domicilio': domicilio.toJson(),
        }
      };
}


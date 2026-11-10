class LoginRequest {
  final String correo;
  final String password;
  final String plataforma; // "WEB" o "MOVIL"
  final bool forzarCierreSesion;

  LoginRequest({
    required this.correo,
    required this.password,
    this.plataforma = 'WEB',
    this.forzarCierreSesion = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'correo': correo.trim(),
      'password': password,
      'plataforma': plataforma.toUpperCase(),
      'forzarCierreSesion': forzarCierreSesion,
    };
  }
}


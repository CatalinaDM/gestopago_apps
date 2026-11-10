class Verificar2faRequest {
  final String correo;
  final String codigoOtp;
  final String plataforma;
  final bool forzarCierreSesion;

  Verificar2faRequest({
    required this.correo,
    required this.codigoOtp,
    this.plataforma = 'WEB',
    this.forzarCierreSesion = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'correo': correo.trim(),
      'codigoOtp': codigoOtp.trim(),
      'plataforma': plataforma.toUpperCase(),
      'forzarCierreSesion': forzarCierreSesion,
    };
  }
}


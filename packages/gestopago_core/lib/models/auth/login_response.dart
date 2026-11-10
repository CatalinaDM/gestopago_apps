class LoginResponse {
  final String? token;
  final String tokenType;
  final int? usuarioId;
  final int? clienteId;
  final String? correo;
  final int? rol;
  final bool requiere2fa;
  final bool requiereConfirmacionCierre;
  final String? plataformaActiva;
  final String? demoOtp;
  final String? mensaje;

  LoginResponse({
    this.token,
    this.tokenType = 'Bearer',
    this.usuarioId,
    this.clienteId,
    this.correo,
    this.rol,
    this.requiere2fa = false,
    this.requiereConfirmacionCierre = false,
    this.plataformaActiva,
    this.demoOtp,
    this.mensaje,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] as String?,
      tokenType: json['tokenType'] as String? ?? 'Bearer',
      usuarioId: json['usuarioId'] as int?,
      clienteId: json['clienteId'] as int?,
      correo: json['correo'] as String?,
      rol: json['rol'] as int?,
      requiere2fa: json['requiere2fa'] as bool? ?? false,
      requiereConfirmacionCierre: json['requiereConfirmacionCierre'] as bool? ?? false,
      plataformaActiva: json['plataformaActiva'] as String?,
      demoOtp: json['demoOtp'] as String?,
      mensaje: json['mensaje'] as String?,
    );
  }
}


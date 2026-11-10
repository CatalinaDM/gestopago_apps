class UserSession {
  final int usuarioId;
  final int? clienteId;
  final String correo;
  final int rol;
  final String token;
  final String plataforma;

  UserSession({
    required this.usuarioId,
    this.clienteId,
    required this.correo,
    required this.rol,
    required this.token,
    required this.plataforma,
  });

  bool get isAdmin => rol == 1;

  Map<String, dynamic> toJson() {
    return {
      'usuarioId': usuarioId,
      'clienteId': clienteId,
      'correo': correo,
      'rol': rol,
      'token': token,
      'plataforma': plataforma,
    };
  }

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      usuarioId: json['usuarioId'] as int,
      clienteId: json['clienteId'] as int?,
      correo: json['correo'] as String,
      rol: json['rol'] as int? ?? 2,
      token: json['token'] as String,
      plataforma: json['plataforma'] as String? ?? 'WEB',
    );
  }
}


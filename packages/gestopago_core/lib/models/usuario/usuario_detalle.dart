class UsuarioDetalle {
  final int id;
  final int? clienteId;
  final String correo;
  final int rol;
  final int intentosFallidos;
  final bool activo;
  final DateTime? fechaCreacion;

  UsuarioDetalle({
    required this.id,
    this.clienteId,
    required this.correo,
    required this.rol,
    required this.intentosFallidos,
    required this.activo,
    this.fechaCreacion,
  });

  bool get isAdmin => rol == 1;
  bool get isBloqueado => !activo || intentosFallidos >= 3;

  factory UsuarioDetalle.fromJson(Map<String, dynamic> json) {
    return UsuarioDetalle(
      id: (json['id'] as num?)?.toInt() ?? 0,
      clienteId: (json['clienteId'] as num?)?.toInt(),
      correo: json['correo']?.toString() ?? '',
      rol: (json['rol'] as num?)?.toInt() ?? 2,
      intentosFallidos: (json['intentosFallidos'] as num?)?.toInt() ?? 0,
      activo: json['activo'] as bool? ?? true,
      fechaCreacion: json['fechaCreacion'] != null
          ? DateTime.tryParse(json['fechaCreacion'].toString())
          : null,
    );
  }
}

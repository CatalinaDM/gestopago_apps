class EstadoNip {
  final bool nipConfigurado;
  final bool bloqueado;
  final DateTime? bloqueadoHasta;
  final DateTime? fechaActualizacionNip;
  final String? mensaje;

  EstadoNip({
    required this.nipConfigurado,
    this.bloqueado = false,
    this.bloqueadoHasta,
    this.fechaActualizacionNip,
    this.mensaje,
  });

  factory EstadoNip.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    return EstadoNip(
      nipConfigurado: json['nipConfigurado'] as bool? ?? false,
      bloqueado: json['bloqueado'] as bool? ?? false,
      bloqueadoHasta: parseDate(json['bloqueadoHasta']),
      fechaActualizacionNip: parseDate(json['fechaActualizacionNip']),
      mensaje: json['mensaje']?.toString(),
    );
  }
}

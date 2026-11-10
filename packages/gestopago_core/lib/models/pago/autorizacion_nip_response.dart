class AutorizacionNipResponse {
  final String nip;
  final int segundosVigencia;
  final String mensaje;

  AutorizacionNipResponse({
    required this.nip,
    required this.segundosVigencia,
    required this.mensaje,
  });

  factory AutorizacionNipResponse.fromJson(Map<String, dynamic> json) {
    return AutorizacionNipResponse(
      nip: json['nip'] as String? ?? '',
      segundosVigencia: json['segundosVigencia'] as int? ?? 120,
      mensaje: json['mensaje'] as String? ?? 'NIP generado correctamente',
    );
  }
}


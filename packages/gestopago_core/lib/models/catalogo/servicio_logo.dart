class ServicioLogo {
  final int idServicio;
  final String formato;
  final String imagenBase64;
  final String dataUri;

  ServicioLogo({
    required this.idServicio,
    required this.formato,
    required this.imagenBase64,
    required this.dataUri,
  });

  factory ServicioLogo.fromJson(Map<String, dynamic> json) {
    return ServicioLogo(
      idServicio: json['idServicio'] as int? ?? 0,
      formato: json['formato'] as String? ?? 'png',
      imagenBase64: json['imagenBase64'] as String? ?? '',
      dataUri: json['dataUri'] as String? ?? '',
    );
  }
}


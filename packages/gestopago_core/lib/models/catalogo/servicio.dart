class Servicio {
  final int idServicio;
  final String servicio;
  final int? idCatTipoServicio;
  String? logoDataUri;

  Servicio({
    required this.idServicio,
    required this.servicio,
    this.idCatTipoServicio,
    this.logoDataUri,
  });

  factory Servicio.fromJson(Map<String, dynamic> json) {
    return Servicio(
      idServicio: json['idServicio'] as int? ?? 0,
      servicio: json['servicio'] as String? ?? 'Servicio',
      idCatTipoServicio: json['idCatTipoServicio'] as int?,
      logoDataUri: json['logoDataUri'] as String?,
    );
  }
}


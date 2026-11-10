class HistorialCompra {
  final int id;
  final DateTime fechaHora;
  final int idProducto;
  final int idServicio;
  final String nombreProducto;
  final String nombreServicio;
  final double monto;
  final double comision;
  final double totalCobrado;
  final String upc;
  final String? referencia;
  final String? telefono;
  final String? numAutorizacion;
  final String? folio;
  final String? pin;
  final String? leyenda;
  final String estado;

  HistorialCompra({
    required this.id,
    required this.fechaHora,
    required this.idProducto,
    required this.idServicio,
    required this.nombreProducto,
    required this.nombreServicio,
    required this.monto,
    required this.comision,
    required this.totalCobrado,
    required this.upc,
    this.referencia,
    this.telefono,
    this.numAutorizacion,
    this.folio,
    this.pin,
    this.leyenda,
    required this.estado,
  });

  factory HistorialCompra.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return HistorialCompra(
      id: json['id'] as int? ?? 0,
      fechaHora: json['fechaHora'] != null
          ? DateTime.tryParse(json['fechaHora'].toString()) ?? DateTime.now()
          : DateTime.now(),
      idProducto: json['idProducto'] as int? ?? 0,
      idServicio: json['idServicio'] as int? ?? 0,
      nombreProducto: json['nombreProducto'] as String? ?? 'Producto',
      nombreServicio: json['nombreServicio'] as String? ?? 'Servicio',
      monto: parseDouble(json['monto']),
      comision: parseDouble(json['comision']),
      totalCobrado: parseDouble(json['totalCobrado']),
      upc: json['upc'] as String? ?? '',
      referencia: json['referencia'] as String?,
      telefono: json['telefono'] as String?,
      numAutorizacion: json['numAutorizacion'] as String?,
      folio: json['folio'] as String?,
      pin: json['pin'] as String?,
      leyenda: json['leyenda'] as String?,
      estado: json['estado'] as String? ?? 'EXITOSA',
    );
  }
}


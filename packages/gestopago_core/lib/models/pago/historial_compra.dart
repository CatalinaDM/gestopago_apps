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
  final String? mensaje;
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
    this.mensaje,
    required this.estado,
  });

  bool get isExitosa => estado == 'EXITOSA' || estado == 'APROBADA';
  bool get isRechazada => estado == 'FALLIDA' || estado == 'RECHAZADA';
  bool get isPendiente => estado == 'EN_REVISION' || estado == 'PENDIENTE';

  String get estadoLabel {
    if (isExitosa) return 'APROBADA';
    if (isRechazada) return 'RECHAZADA';
    return 'EN REVISIÓN';
  }

  /// Devuelve un mensaje limpio y legible para el usuario, filtrando detalles técnicos.
  String get mensajeAmigable {
    final raw = (mensaje ?? '').trim();
    final lower = raw.toLowerCase();
    if (isExitosa) {
      return 'Pago aplicado exitosamente por el proveedor.';
    }
    if (raw.isEmpty ||
        raw.contains('{') ||
        raw.contains('}') ||
        raw.contains('=') ||
        lower.contains('validips') ||
        lower.contains('validationcompleted') ||
        lower.contains('codigodispositivo') ||
        raw.length > 150) {
      return 'El proveedor no pudo autorizar el pago en este momento. No se aplicó ningún cargo a tu cuenta.';
    }
    return raw;
  }

  factory HistorialCompra.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return HistorialCompra(
      id: (json['id'] as num?)?.toInt() ?? 0,
      fechaHora: json['fechaHora'] != null
          ? DateTime.tryParse(json['fechaHora'].toString()) ?? DateTime.now()
          : DateTime.now(),
      idProducto: (json['idProducto'] as num?)?.toInt() ?? 0,
      idServicio: (json['idServicio'] as num?)?.toInt() ?? 0,
      nombreProducto: json['nombreProducto']?.toString() ?? 'Producto',
      nombreServicio: json['nombreServicio']?.toString() ?? 'Servicio',
      monto: parseDouble(json['monto']),
      comision: parseDouble(json['comision']),
      totalCobrado: parseDouble(json['totalCobrado']),
      upc: json['upc']?.toString() ?? '',
      referencia: json['referencia']?.toString(),
      telefono: json['telefono']?.toString(),
      numAutorizacion: json['numAutorizacion']?.toString(),
      folio: json['folio']?.toString(),
      pin: json['pin']?.toString(),
      leyenda: json['leyenda']?.toString(),
      mensaje: json['mensaje']?.toString(),
      estado: json['estado']?.toString() ?? 'EXITOSA',
    );
  }
}

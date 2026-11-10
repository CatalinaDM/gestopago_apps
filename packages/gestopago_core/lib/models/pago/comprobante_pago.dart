class ComprobantePago {
  final int? idTransaccion;
  final String? folio;
  final String upc;
  final String estado; // "EXITOSA", "FALLIDA", "EN_REVISION", "RECHAZADA"
  final String? numAutorizacion;
  final String? pinEntregado;
  final String? leyenda;
  final double? monto;
  final double? comision;
  final double? totalCobrado;
  final double? saldoPosterior;
  final String? mensaje;
  final DateTime fechaHora;

  ComprobantePago({
    this.idTransaccion,
    this.folio,
    required this.upc,
    required this.estado,
    this.numAutorizacion,
    this.pinEntregado,
    this.leyenda,
    this.monto,
    this.comision,
    this.totalCobrado,
    this.saldoPosterior,
    this.mensaje,
    DateTime? fechaHora,
  }) : fechaHora = fechaHora ?? DateTime.now();

  bool get isExitoso => estado == 'EXITOSA' || estado == 'EXITOSO';
  bool get isPendiente => estado == 'EN_REVISION' || estado == 'PENDIENTE';
  bool get isRechazado => estado == 'FALLIDA' || estado == 'RECHAZADA' || estado == 'RECHAZADO';

  factory ComprobantePago.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return ComprobantePago(
      idTransaccion: json['idTransaccion'] as int?,
      folio: json['folio'] as String?,
      upc: json['upc'] as String? ?? 'N/A',
      estado: json['estado'] as String? ?? 'EXITOSA',
      numAutorizacion: json['numAutorizacion'] as String?,
      pinEntregado: json['pinEntregado'] as String?,
      leyenda: json['leyenda'] as String?,
      monto: parseDouble(json['monto']),
      comision: parseDouble(json['comision']),
      totalCobrado: parseDouble(json['totalCobrado']),
      saldoPosterior: parseDouble(json['saldoPosterior']),
      mensaje: json['mensaje'] as String?,
      fechaHora: json['fechaHora'] != null
          ? DateTime.tryParse(json['fechaHora'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}


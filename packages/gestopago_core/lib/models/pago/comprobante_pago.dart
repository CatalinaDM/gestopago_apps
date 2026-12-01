class ComprobantePago {
  final int? idTransaccion;
  final String? folio;
  final String upc;
  final String estado; // "EXITOSA", "APROBADA", "FALLIDA", "EN_REVISION", "RECHAZADA"
  final String? numAutorizacion;
  final String? pinEntregado;
  final String? leyenda;
  final double? monto;
  final double? comision;
  final double? totalCobrado;
  final double? saldoPosterior;
  final String? mensaje;
  final String? servicio;
  final String? producto;
  final String? numeroCuenta;
  final String? referencia;
  final String? telefono;
  final String? logoUrl;
  final String? dateSendTx;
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
    this.servicio,
    this.producto,
    this.numeroCuenta,
    this.referencia,
    this.telefono,
    this.logoUrl,
    this.dateSendTx,
    DateTime? fechaHora,
  }) : fechaHora = fechaHora ?? DateTime.now();

  bool get isExitoso => estado == 'EXITOSA' || estado == 'EXITOSO' || estado == 'APROBADA' || estado == 'APROBADO';
  bool get isPendiente => estado == 'EN_REVISION' || estado == 'PENDIENTE';
  bool get isRechazado => estado == 'FALLIDA' || estado == 'RECHAZADA' || estado == 'RECHAZADO';

  String get mensajeAmigable {
    final raw = (mensaje ?? '').trim();
    final lower = raw.toLowerCase();
    if (isExitoso) {
      return 'Pago aplicado exitosamente. Se envió una copia de este comprobante a tu correo electrónico registrado.';
    }
    if (raw.isEmpty ||
        raw.contains('{') ||
        raw.contains('}') ||
        raw.contains('=') ||
        lower.contains('validips') ||
        lower.contains('validationcompleted') ||
        lower.contains('codigodispositivo') ||
        raw.length > 260) {
      return 'El proveedor de servicios no está disponible temporalmente o no aceptó el pago. No se aplicó ningún cargo a tu cuenta.';
    }
    return raw;
  }

  ComprobantePago conLeyendaFallback(String? leyendaFallback) {
    if (leyenda != null && leyenda!.trim().isNotEmpty) {
      return this;
    }
    if (leyendaFallback == null || leyendaFallback.trim().isEmpty) {
      return this;
    }
    return ComprobantePago(
      idTransaccion: idTransaccion,
      folio: folio,
      upc: upc,
      estado: estado,
      numAutorizacion: numAutorizacion,
      pinEntregado: pinEntregado,
      leyenda: leyendaFallback.trim(),
      monto: monto,
      comision: comision,
      totalCobrado: totalCobrado,
      saldoPosterior: saldoPosterior,
      mensaje: mensaje,
      servicio: servicio,
      producto: producto,
      numeroCuenta: numeroCuenta,
      referencia: referencia,
      telefono: telefono,
      logoUrl: logoUrl,
      dateSendTx: dateSendTx,
      fechaHora: fechaHora,
    );
  }

  factory ComprobantePago.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return ComprobantePago(
      idTransaccion: json['idTransaccion'] as int?,
      folio: json['folio']?.toString(),
      upc: json['upc']?.toString() ?? 'N/A',
      estado: json['estado']?.toString() ?? 'EXITOSA',
      numAutorizacion: json['numAutorizacion']?.toString(),
      pinEntregado: (json['pinEntregado'] ?? json['pin'])?.toString(),
      leyenda: json['leyenda']?.toString(),
      monto: parseDouble(json['monto']),
      comision: parseDouble(json['comision']),
      totalCobrado: parseDouble(json['totalCobrado']),
      saldoPosterior: parseDouble(json['saldoPosterior'] ?? json['saldoDisponible']),
      mensaje: json['mensaje']?.toString(),
      servicio: json['servicio']?.toString(),
      producto: json['producto']?.toString(),
      numeroCuenta: json['numeroCuenta']?.toString(),
      referencia: (json['referencia'] ?? json['telefono'])?.toString(),
      telefono: (json['telefono'] ?? json['referencia'])?.toString(),
      logoUrl: json['logoUrl']?.toString(),
      dateSendTx: json['dateSendTx']?.toString(),
      fechaHora: json['fechaHora'] != null
          ? DateTime.tryParse(json['fechaHora'].toString()) ?? DateTime.now()
          : (json['fechaOperacion'] != null
              ? DateTime.tryParse(json['fechaOperacion'].toString()) ?? DateTime.now()
              : DateTime.now()),
    );
  }
}


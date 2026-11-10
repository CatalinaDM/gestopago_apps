class RealizarPagoRequest {
  final String numeroCuenta;
  final int idProducto;
  final String? telefono;
  final String? referencia;
  final double monto;
  final String pin; // NIP transaccional

  RealizarPagoRequest({
    required this.numeroCuenta,
    required this.idProducto,
    this.telefono,
    this.referencia,
    required this.monto,
    required this.pin,
  });

  Map<String, dynamic> toJson() {
    return {
      'datos': {
        'numeroCuenta': numeroCuenta,
        'idProducto': idProducto,
        'telefono': telefono ?? '',
        'referencia': referencia ?? '',
        'monto': monto,
        'pin': pin,
      }
    };
  }
}


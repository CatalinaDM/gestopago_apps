class Cuenta {
  final int id;
  final int? clienteId;
  final String numeroCuenta;
  final double saldo;
  final bool activo;
  final DateTime? fechaCreacion;

  Cuenta({
    required this.id,
    this.clienteId,
    required this.numeroCuenta,
    required this.saldo,
    required this.activo,
    this.fechaCreacion,
  });

  factory Cuenta.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return Cuenta(
      id: (json['id'] as num?)?.toInt() ?? 0,
      clienteId: (json['clienteId'] as num?)?.toInt(),
      numeroCuenta: json['numeroCuenta']?.toString() ?? '',
      saldo: parseDouble(json['saldo']),
      activo: json['activo'] as bool? ?? true,
      fechaCreacion: json['fechaCreacion'] != null
          ? DateTime.tryParse(json['fechaCreacion'].toString())
          : null,
    );
  }
}

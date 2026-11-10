class Cuenta {
  final int id;
  final String numeroCuenta;
  final double saldo;
  final bool activo;

  Cuenta({
    required this.id,
    required this.numeroCuenta,
    required this.saldo,
    required this.activo,
  });

  factory Cuenta.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return Cuenta(
      id: json['id'] as int? ?? 0,
      numeroCuenta: json['numeroCuenta'] as String? ?? '',
      saldo: parseDouble(json['saldo']),
      activo: json['activo'] as bool? ?? true,
    );
  }
}


class Producto {
  final int idProducto;
  final int idServicio;
  final String producto;
  final double? precio;
  final String modoCaptura; // "RECARGA", "PAGO_REFERENCIA", "PAGO_CODIGO_BARRAS", "PREPAGO_PIN"
  final bool requiereTelefono;
  final bool requiereReferencia;
  final bool requiereMonto;
  final bool montoFijo;
  final String etiquetaCampo;
  final String? legend;

  Producto({
    required this.idProducto,
    required this.idServicio,
    required this.producto,
    this.precio,
    required this.modoCaptura,
    required this.requiereTelefono,
    required this.requiereReferencia,
    required this.requiereMonto,
    required this.montoFijo,
    required this.etiquetaCampo,
    this.legend,
  });

  String? get leyenda => legend;

  factory Producto.fromJson(Map<String, dynamic> json) {
    double? parsePrecio(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString());
    }

    return Producto(
      idProducto: json['idProducto'] as int? ?? 0,
      idServicio: json['idServicio'] as int? ?? 0,
      producto: (json['producto'] ?? json['nombre'])?.toString() ?? 'Producto',
      precio: parsePrecio(json['precio']),
      modoCaptura: json['modoCaptura'] as String? ?? 'PAGO_REFERENCIA',
      requiereTelefono: json['requiereTelefono'] as bool? ?? false,
      requiereReferencia: json['requiereReferencia'] as bool? ?? false,
      requiereMonto: json['requiereMonto'] as bool? ?? true,
      montoFijo: json['montoFijo'] as bool? ?? false,
      etiquetaCampo: json['etiquetaCampo'] as String? ?? 'Referencia',
      legend: (json['leyenda'] ?? json['legend'])?.toString(),
    );
  }
}


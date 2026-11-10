class Categoria {
  final int idCatTipoServicio;
  final String nombre;
  final int totalServicios;

  Categoria({
    required this.idCatTipoServicio,
    required this.nombre,
    required this.totalServicios,
  });

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      idCatTipoServicio: json['idCatTipoServicio'] as int? ?? 0,
      nombre: json['nombre'] as String? ?? 'Sin categoría',
      totalServicios: json['totalServicios'] as int? ?? 0,
    );
  }
}


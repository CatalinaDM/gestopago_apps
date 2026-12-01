import 'cliente_perfil.dart';

class ClienteConsultaFiltro {
  final int? id;
  final String? curp;
  final String? rfc;
  final String? email;
  final String? numeroCuenta;
  final String? filtro;
  final bool? soloActivos;
  final String? fechaInicio; // YYYY-MM-DD
  final String? fechaFin; // YYYY-MM-DD
  final int pagina;
  final int tamano;

  ClienteConsultaFiltro({
    this.id,
    this.curp,
    this.rfc,
    this.email,
    this.numeroCuenta,
    this.filtro,
    this.soloActivos,
    this.fechaInicio,
    this.fechaFin,
    this.pagina = 0,
    this.tamano = 10,
  });

  Map<String, dynamic> toJson() {
    final datos = <String, dynamic>{
      'pagina': pagina,
      'tamano': tamano,
    };
    if (id != null) datos['id'] = id;
    if (curp != null && curp!.trim().isNotEmpty) datos['curp'] = curp!.trim();
    if (rfc != null && rfc!.trim().isNotEmpty) datos['rfc'] = rfc!.trim();
    if (email != null && email!.trim().isNotEmpty) datos['email'] = email!.trim();
    if (numeroCuenta != null && numeroCuenta!.trim().isNotEmpty) {
      datos['numeroCuenta'] = numeroCuenta!.trim();
    }
    if (filtro != null && filtro!.trim().isNotEmpty) datos['filtro'] = filtro!.trim();
    if (soloActivos != null) datos['soloActivos'] = soloActivos;
    if (fechaInicio != null && fechaInicio!.trim().isNotEmpty) {
      datos['fechaInicio'] = fechaInicio!.trim();
    }
    if (fechaFin != null && fechaFin!.trim().isNotEmpty) {
      datos['fechaFin'] = fechaFin!.trim();
    }
    return {'datos': datos};
  }
}

class PaginaClientes {
  final List<ClientePerfil> content;
  final int totalElements;
  final int totalPages;
  final int number;
  final int size;
  final bool first;
  final bool last;

  PaginaClientes({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.number,
    required this.size,
    required this.first,
    required this.last,
  });

  factory PaginaClientes.empty() => PaginaClientes(
        content: const [],
        totalElements: 0,
        totalPages: 0,
        number: 0,
        size: 10,
        first: true,
        last: true,
      );

  factory PaginaClientes.fromJson(Map<String, dynamic> json) {
    final rawList = json['content'];
    final items = rawList is List
        ? rawList.map((e) => ClientePerfil.fromJson(e as Map<String, dynamic>)).toList()
        : <ClientePerfil>[];

    return PaginaClientes(
      content: items,
      totalElements: (json['totalElements'] as num?)?.toInt() ?? items.length,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
      number: (json['number'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 10,
      first: json['first'] as bool? ?? true,
      last: json['last'] as bool? ?? true,
    );
  }
}

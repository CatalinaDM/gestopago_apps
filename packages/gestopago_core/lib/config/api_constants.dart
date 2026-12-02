class ApiConstants {
  // En emulador Android se usa 10.0.2.2 para localhost; en Web y pruebas directas localhost:8081
  static const String defaultLocalUrl = 'http://localhost:8081';
  static const String androidEmulatorUrl = 'http://10.0.2.2:8081';
  static const String _envApiUrl = String.fromEnvironment('API_URL', defaultValue: '');

  static String get baseUrl {
    final trimmed = _envApiUrl.trim();
    if (trimmed.isNotEmpty) {
      final normalized = (trimmed.startsWith('http://') || trimmed.startsWith('https://'))
          ? trimmed
          : 'https://$trimmed';
      return normalized.endsWith('/') ? normalized.substring(0, normalized.length - 1) : normalized;
    }
    return defaultLocalUrl;
  }

  // Endpoints Autenticación y 2FA
  static const String login = '/auth/login';
  static const String verificar2fa = '/auth/verificar-2fa';
  static const String reenviar2fa = '/auth/reenviar-2fa';
  static const String logout = '/auth/logout';
  static const String estadoSesion = '/auth/estado-sesion';

  // Endpoints Catálogo
  static const String catalogoCategorias = '/catalogo/categorias';
  static const String catalogoServicios = '/catalogo/servicios';
  static const String catalogoProductos = '/catalogo/productos';
  static const String catalogoServicioLogo = '/catalogo/servicio-logo';

  // Endpoints Pagos y Compras
  static const String realizarPago = '/pagos/servicios';
  static const String historialCompras = '/pagos/historial';
  static const String detalleCompra = '/pagos/historial/detalle';

  // Endpoints Clientes
  static const String clientes = '/clientes';
  static const String verificarCorreo = '/clientes/verificar-correo';
  static const String miPerfil = '/clientes/me';
  static const String consultarClientes = '/clientes/consulta';
  static const String cambiarEstadoCliente = '/clientes/estado';

  // Endpoints Cuentas Bancarias
  static const String misCuentas = '/cuentas/me';
  static const String consultarCuenta = '/cuentas/consulta';
  static const String consultarSaldo = '/cuentas/saldo';
  static const String depositarCuenta = '/cuentas/depositar';
  static const String cuentasActivas = '/cuentas/activas';
  static const String cambiarEstadoCuenta = '/cuentas/estado';

  // Endpoints Usuarios, Seguridad y NIP
  static const String estadoNip = '/usuarios/nip/estado';
  static const String configurarNip = '/usuarios/nip/configurar';
  static const String actualizarNip = '/usuarios/nip/actualizar';
  static const String actualizarPassword = '/usuarios/actualizar-password';
  static const String consultarUsuario = '/usuarios/consulta';
  static const String desbloquearUsuario = '/usuarios/desbloquear';
}

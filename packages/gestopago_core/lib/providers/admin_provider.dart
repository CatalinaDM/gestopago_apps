import 'package:flutter/foundation.dart';
import '../models/cliente/cliente_actualiza_request.dart';
import '../models/cliente/cliente_perfil.dart';
import '../models/cliente/pagina_clientes.dart';
import '../models/cuenta/cuenta.dart';
import '../models/usuario/usuario_detalle.dart';
import '../repositories/admin_repository.dart';

class AdminProvider extends ChangeNotifier {
  final AdminRepository adminRepository;

  bool _isLoadingClientes = false;
  bool _isLoadingCuentas = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  PaginaClientes _paginaClientes = PaginaClientes.empty();
  ClienteConsultaFiltro _ultimoFiltro = ClienteConsultaFiltro();
  List<Cuenta> _cuentasActivas = [];
  Cuenta? _cuentaConsultada;
  UsuarioDetalle? _usuarioConsultado;

  AdminProvider({required this.adminRepository});

  bool get isLoadingClientes => _isLoadingClientes;
  bool get isLoadingCuentas => _isLoadingCuentas;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  PaginaClientes get paginaClientes => _paginaClientes;
  List<ClientePerfil> get clientes => _paginaClientes.content;
  ClienteConsultaFiltro get ultimoFiltro => _ultimoFiltro;
  List<Cuenta> get cuentasActivas => _cuentasActivas;
  Cuenta? get cuentaConsultada => _cuentaConsultada;
  UsuarioDetalle? get usuarioConsultado => _usuarioConsultado;

  Future<void> consultarClientes([ClienteConsultaFiltro? filtro]) async {
    _isLoadingClientes = true;
    _errorMessage = null;
    if (filtro != null) {
      _ultimoFiltro = filtro;
    }
    notifyListeners();

    try {
      _paginaClientes = await adminRepository.consultarClientes(_ultimoFiltro);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingClientes = false;
      notifyListeners();
    }
  }

  Future<void> irAPagina(int nuevaPagina) async {
    final f = ClienteConsultaFiltro(
      id: _ultimoFiltro.id,
      curp: _ultimoFiltro.curp,
      rfc: _ultimoFiltro.rfc,
      email: _ultimoFiltro.email,
      numeroCuenta: _ultimoFiltro.numeroCuenta,
      filtro: _ultimoFiltro.filtro,
      soloActivos: _ultimoFiltro.soloActivos,
      fechaInicio: _ultimoFiltro.fechaInicio,
      fechaFin: _ultimoFiltro.fechaFin,
      pagina: nuevaPagina,
      tamano: _ultimoFiltro.tamano,
    );
    await consultarClientes(f);
  }

  Future<String?> cambiarEstadoCliente({
    required int clienteId,
    required String accion,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final msg = await adminRepository.cambiarEstadoCliente(
        clienteId: clienteId,
        accion: accion,
      );
      await consultarClientes(_ultimoFiltro);
      await cargarCuentasActivas();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<ClientePerfil?> actualizarCliente(ClienteActualizaRequest request) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final actualizado = await adminRepository.actualizarCliente(request);
      await consultarClientes(_ultimoFiltro);
      return actualizado;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> cargarCuentasActivas() async {
    _isLoadingCuentas = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cuentasActivas = await adminRepository.obtenerCuentasActivas();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingCuentas = false;
      notifyListeners();
    }
  }

  Future<Cuenta?> consultarCuentaPorNumero(String numeroCuenta) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cuentaConsultada = await adminRepository.consultarCuenta(numeroCuenta);
      return _cuentaConsultada;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _cuentaConsultada = null;
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> depositarCuenta({
    required String numeroCuenta,
    required double monto,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await adminRepository.depositarCuenta(
        numeroCuenta: numeroCuenta,
        monto: monto,
      );
      await cargarCuentasActivas();
      if (_paginaClientes.content.isNotEmpty) {
        await consultarClientes(_ultimoFiltro);
      }
      if (_cuentaConsultada?.numeroCuenta == numeroCuenta.trim()) {
        _cuentaConsultada = await adminRepository.consultarCuenta(numeroCuenta);
      }
      return res['mensaje']?.toString() ?? 'Depósito aplicado exitosamente';
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<Cuenta?> cambiarEstadoCuenta({
    required String numeroCuenta,
    required bool activo,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cuenta = await adminRepository.cambiarEstadoCuenta(
        numeroCuenta: numeroCuenta,
        activo: activo,
      );
      await cargarCuentasActivas();
      if (_paginaClientes.content.isNotEmpty) {
        await consultarClientes(_ultimoFiltro);
      }
      if (_cuentaConsultada?.numeroCuenta == numeroCuenta.trim()) {
        _cuentaConsultada = cuenta;
      }
      return cuenta;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<UsuarioDetalle?> consultarUsuarioPorId(int usuarioId) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _usuarioConsultado = await adminRepository.consultarUsuarioPorId(usuarioId);
      return _usuarioConsultado;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _usuarioConsultado = null;
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> desbloquearUsuario(int usuarioId) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final msg = await adminRepository.desbloquearUsuario(usuarioId);
      if (_usuarioConsultado?.id == usuarioId) {
        _usuarioConsultado = await adminRepository.consultarUsuarioPorId(usuarioId);
      }
      if (_paginaClientes.content.isNotEmpty) {
        await consultarClientes(_ultimoFiltro);
      }
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void limpiarCuentaConsultada() {
    _cuentaConsultada = null;
    notifyListeners();
  }

  void limpiarUsuarioConsultado() {
    _usuarioConsultado = null;
    notifyListeners();
  }
}

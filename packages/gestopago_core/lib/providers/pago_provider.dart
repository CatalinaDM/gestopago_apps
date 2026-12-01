import 'package:flutter/foundation.dart';
import '../models/cliente/cliente_actualiza_request.dart';
import '../models/cliente/cliente_perfil.dart';
import '../models/cuenta/cuenta.dart';
import '../models/pago/comprobante_pago.dart';
import '../models/pago/historial_compra.dart';
import '../models/pago/realizar_pago_request.dart';
import '../models/usuario/estado_nip.dart';
import '../repositories/pago_repository.dart';

class PagoProvider extends ChangeNotifier {
  final PagoRepository pagoRepository;

  bool _isLoading = false;
  bool _isProcessingPago = false;
  bool _isLoadingPerfil = false;
  bool _isLoadingNip = false;
  bool _isSavingNip = false;
  String? _errorMessage;

  List<Cuenta> _cuentas = [];
  Cuenta? _selectedCuenta;
  ClientePerfil? _clientePerfil;
  EstadoNip? _estadoNip;

  ComprobantePago? _ultimoComprobante;
  List<HistorialCompra> _historial = [];

  PagoProvider({required this.pagoRepository});

  bool get isLoading => _isLoading;
  bool get isProcessingPago => _isProcessingPago;
  bool get isLoadingPerfil => _isLoadingPerfil;
  bool get isLoadingNip => _isLoadingNip;
  bool get isSavingNip => _isSavingNip;
  String? get errorMessage => _errorMessage;

  List<Cuenta> get cuentas => _cuentas;
  Cuenta? get selectedCuenta => _selectedCuenta;
  ClientePerfil? get clientePerfil => _clientePerfil;
  EstadoNip? get estadoNip => _estadoNip;
  bool get tieneNipConfigurado => _estadoNip?.nipConfigurado ?? false;
  bool get nipBloqueado => _estadoNip?.bloqueado ?? false;

  ComprobantePago? get ultimoComprobante => _ultimoComprobante;
  List<HistorialCompra> get historial => _historial;

  Future<void> cargarCuentas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cuentas = await pagoRepository.obtenerMisCuentas();
      if (_cuentas.isNotEmpty) {
        if (_selectedCuenta == null) {
          _selectedCuenta = _cuentas.first;
        } else {
          final match = _cuentas.where((c) => c.numeroCuenta == _selectedCuenta!.numeroCuenta);
          _selectedCuenta = match.isNotEmpty ? match.first : _cuentas.first;
        }
      } else {
        _selectedCuenta = null;
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cargarPerfilCompleto() async {
    _isLoadingPerfil = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        pagoRepository.obtenerMiPerfil().catchError((_) => null),
        pagoRepository.obtenerEstadoNip().catchError((_) => EstadoNip(nipConfigurado: false)),
        pagoRepository.obtenerMisCuentas().catchError((_) => <Cuenta>[]),
      ]);

      _clientePerfil = results[0] as ClientePerfil?;
      _estadoNip = results[1] as EstadoNip?;
      final cuentasCargadas = results[2] as List<Cuenta>;
      if (cuentasCargadas.isNotEmpty) {
        _cuentas = cuentasCargadas;
        if (_selectedCuenta == null) {
          _selectedCuenta = _cuentas.first;
        } else {
          final match = _cuentas.where((c) => c.numeroCuenta == _selectedCuenta!.numeroCuenta);
          _selectedCuenta = match.isNotEmpty ? match.first : _cuentas.first;
        }
      } else if (_clientePerfil != null && _clientePerfil!.cuentas.isNotEmpty) {
        _cuentas = _clientePerfil!.cuentas;
        _selectedCuenta ??= _cuentas.first;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingPerfil = false;
      notifyListeners();
    }
  }

  Future<EstadoNip?> cargarEstadoNip() async {
    _isLoadingNip = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _estadoNip = await pagoRepository.obtenerEstadoNip();
      _isLoadingNip = false;
      notifyListeners();
      return _estadoNip;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoadingNip = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> configurarNip({
    required String nipNuevo,
    required String confirmarNip,
  }) async {
    _isSavingNip = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await pagoRepository.configurarNip(
        nipNuevo: nipNuevo,
        confirmarNip: confirmarNip,
      );
      _estadoNip = EstadoNip(
        nipConfigurado: true,
        bloqueado: false,
        fechaActualizacionNip: DateTime.now(),
      );
      _isSavingNip = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSavingNip = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarNip({
    required String nipActual,
    required String nipNuevo,
    required String confirmarNip,
  }) async {
    _isSavingNip = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await pagoRepository.actualizarNip(
        nipActual: nipActual,
        nipNuevo: nipNuevo,
        confirmarNip: confirmarNip,
      );
      _estadoNip = EstadoNip(
        nipConfigurado: true,
        bloqueado: false,
        fechaActualizacionNip: DateTime.now(),
      );
      _isSavingNip = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSavingNip = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarPassword({
    required int usuarioId,
    required String passwordActual,
    required String passwordNuevo,
  }) async {
    _isSavingNip = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await pagoRepository.actualizarPassword(
        usuarioId: usuarioId,
        passwordActual: passwordActual,
        passwordNuevo: passwordNuevo,
      );
      _isSavingNip = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSavingNip = false;
      notifyListeners();
      return false;
    }
  }

  void seleccionarCuenta(Cuenta cuenta) {
    _selectedCuenta = cuenta;
    notifyListeners();
  }

  Future<bool> actualizarMiPerfil(ClienteActualizaRequest request) async {
    _isSavingNip = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _clientePerfil = await pagoRepository.actualizarMiPerfil(request);
      _isSavingNip = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSavingNip = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> transferirAOtraCuenta({
    required String numeroCuentaDestino,
    required double monto,
  }) async {
    _isSavingNip = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final msg = await pagoRepository.depositarCuenta(
        numeroCuenta: numeroCuentaDestino,
        monto: monto,
      );
      await cargarCuentas();
      _isSavingNip = false;
      notifyListeners();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSavingNip = false;
      notifyListeners();
      return null;
    }
  }

  Future<Cuenta?> cambiarEstadoMiCuenta({
    required String numeroCuenta,
    required bool activo,
  }) async {
    _isSavingNip = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cuentaActualizada = await pagoRepository.cambiarEstadoCuenta(
        numeroCuenta: numeroCuenta,
        activo: activo,
      );
      await cargarCuentas();
      _isSavingNip = false;
      notifyListeners();
      return cuentaActualizada;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSavingNip = false;
      notifyListeners();
      return null;
    }
  }

  Future<ComprobantePago?> ejecutarPago(
    RealizarPagoRequest request, {
    String? nombreServicio,
    String? nombreProducto,
    String? leyenda,
  }) async {
    _isProcessingPago = true;
    _errorMessage = null;
    _ultimoComprobante = null;
    notifyListeners();

    try {
      final comprobante = await pagoRepository.realizarPago(
        request,
        nombreServicio: nombreServicio,
        nombreProducto: nombreProducto,
        leyenda: leyenda,
      );
      _ultimoComprobante = comprobante;
      _isProcessingPago = false;

      if (comprobante.upc != 'SIN-CONEXION') {
        cargarCuentas();
        cargarHistorial();
      }

      notifyListeners();
      return comprobante;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isProcessingPago = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> cargarHistorial() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _historial = await pagoRepository.obtenerHistorialCompras();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<HistorialCompra?> obtenerDetalle(int idTransaccion) async {
    try {
      return await pagoRepository.obtenerDetalleCompra(idTransaccion);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  void limpiarUltimoComprobante() {
    _ultimoComprobante = null;
    notifyListeners();
  }

  void limpiarEstado() {
    _cuentas = [];
    _selectedCuenta = null;
    _clientePerfil = null;
    _estadoNip = null;
    _historial = [];
    _ultimoComprobante = null;
    _errorMessage = null;
    notifyListeners();
  }
}

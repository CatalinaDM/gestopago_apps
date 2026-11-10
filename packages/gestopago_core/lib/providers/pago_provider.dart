import 'package:flutter/foundation.dart';
import '../models/cuenta/cuenta.dart';
import '../models/pago/comprobante_pago.dart';
import '../models/pago/historial_compra.dart';
import '../models/pago/realizar_pago_request.dart';
import '../repositories/pago_repository.dart';

class PagoProvider extends ChangeNotifier {
  final PagoRepository pagoRepository;

  bool _isLoading = false;
  bool _isProcessingPago = false;
  String? _errorMessage;

  List<Cuenta> _cuentas = [];
  Cuenta? _selectedCuenta;

  ComprobantePago? _ultimoComprobante;
  List<HistorialCompra> _historial = [];

  String? _nipGenerado;

  PagoProvider({required this.pagoRepository});

  bool get isLoading => _isLoading;
  bool get isProcessingPago => _isProcessingPago;
  String? get errorMessage => _errorMessage;
  List<Cuenta> get cuentas => _cuentas;
  Cuenta? get selectedCuenta => _selectedCuenta;
  ComprobantePago? get ultimoComprobante => _ultimoComprobante;
  List<HistorialCompra> get historial => _historial;
  String? get nipGenerado => _nipGenerado;

  Future<void> cargarCuentas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cuentas = await pagoRepository.obtenerMisCuentas();
      if (_cuentas.isNotEmpty && _selectedCuenta == null) {
        _selectedCuenta = _cuentas.first;
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  void seleccionarCuenta(Cuenta cuenta) {
    _selectedCuenta = cuenta;
    notifyListeners();
  }

  Future<String?> obtenerNipTransaccional({required double monto}) async {
    if (_selectedCuenta == null) return null;
    try {
      final resp = await pagoRepository.solicitarNipParaPago(
        numeroCuenta: _selectedCuenta!.numeroCuenta,
        monto: monto,
      );
      _nipGenerado = resp.nip;
      notifyListeners();
      return resp.nip;
    } catch (e) {
      debugPrint('Error obteniendo NIP: $e');
      return null;
    }
  }

  Future<ComprobantePago?> ejecutarPago(RealizarPagoRequest request) async {
    _isProcessingPago = true;
    _errorMessage = null;
    _ultimoComprobante = null;
    notifyListeners();

    try {
      final comprobante = await pagoRepository.realizarPago(request);
      _ultimoComprobante = comprobante;
      _isProcessingPago = false;

      // Actualizar cuentas e historial de fondo
      cargarCuentas();
      cargarHistorial();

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
}


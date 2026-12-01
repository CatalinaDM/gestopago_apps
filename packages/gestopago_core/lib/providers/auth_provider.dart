import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/auth/login_request.dart';
import '../models/auth/login_response.dart';
import '../models/auth/user_session.dart';
import '../models/auth/verificar_2fa_request.dart';
import '../models/cliente/cliente_registro_request.dart';
import '../repositories/auth_repository.dart';
import '../storage/secure_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository authRepository;
  final SecureStorageService storageService;

  bool _isLoading = false;
  String? _errorMessage;
  UserSession? _userSession;

  // Estado del flujo 2FA
  bool _esperando2fa = false;
  String? _pendingCorreo;
  String? _demoOtp;

  // Estado de Conflicto de Sesión (Web vs Móvil)
  bool _requiereConfirmacionCierre = false;
  String? _plataformaEnConflicto;

  String? _sessionRevokedMessage;
  Timer? _sessionMonitorTimer;
  bool _verificandoSesion = false;

  AuthProvider({
    required this.authRepository,
    required this.storageService,
  }) {
    _initSession();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserSession? get userSession => _userSession;
  bool get isAuthenticated => _userSession != null;
  bool get esperando2fa => _esperando2fa;
  String? get pendingCorreo => _pendingCorreo;
  String? get demoOtp => _demoOtp;
  bool get requiereConfirmacionCierre => _requiereConfirmacionCierre;
  String? get plataformaEnConflicto => _plataformaEnConflicto;
  String? get sessionRevokedMessage => _sessionRevokedMessage;

  Future<void> _initSession() async {
    final sessionJson = await storageService.getUserSession();
    if (sessionJson != null) {
      try {
        _userSession = UserSession.fromJson(jsonDecode(sessionJson) as Map<String, dynamic>);
        notifyListeners();
        _iniciarMonitoreoSesion();
        unawaited(verificarSesionActiva());
      } catch (e) {
        await storageService.clearAll();
      }
    }
  }

  void _iniciarMonitoreoSesion() {
    _sessionMonitorTimer?.cancel();
    _sessionMonitorTimer = Timer.periodic(
      const Duration(seconds: 8),
      (_) => unawaited(verificarSesionActiva()),
    );
  }

  void _detenerMonitoreoSesion() {
    _sessionMonitorTimer?.cancel();
    _sessionMonitorTimer = null;
  }

  Future<void> verificarSesionActiva() async {
    if (_userSession == null || _verificandoSesion || _sessionRevokedMessage != null) {
      return;
    }
    _verificandoSesion = true;
    try {
      final estado = await authRepository.verificarEstadoSesion();
      if (_userSession != null && estado != null && estado['sesionActiva'] == false) {
        final mensajeServidor = estado['mensaje']?.toString();
        final plataformaActiva = estado['plataformaActiva']?.toString();
        final mensaje = (mensajeServidor != null && mensajeServidor.isNotEmpty)
            ? mensajeServidor
            : (plataformaActiva != null && plataformaActiva.isNotEmpty)
                ? 'Tu sesión ha sido finalizada porque se inició sesión en otro dispositivo ($plataformaActiva).'
                : 'Tu sesión ha sido finalizada. Por favor, inicia sesión nuevamente.';
        notificarSesionRevocada(mensaje);
      }
    } finally {
      _verificandoSesion = false;
    }
  }

  void notificarSesionRevocada(String mensaje) {
    if (_sessionRevokedMessage != null) return;
    _detenerMonitoreoSesion();
    _sessionRevokedMessage = mensaje;
    _userSession = null;
    storageService.clearAll();
    notifyListeners();
  }

  void limpiarAlertaSesionRevocada() {
    _sessionRevokedMessage = null;
    notifyListeners();
  }

  Future<bool> login({
    required String correo,
    required String password,
    required String plataforma,
    bool forzarCierreSesion = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _requiereConfirmacionCierre = false;
    _plataformaEnConflicto = null;
    notifyListeners();

    try {
      final req = LoginRequest(
        correo: correo,
        password: password,
        plataforma: plataforma,
        forzarCierreSesion: forzarCierreSesion,
      );

      final resp = await authRepository.login(req);

      if (resp.requiereConfirmacionCierre) {
        _requiereConfirmacionCierre = true;
        _plataformaEnConflicto = resp.plataformaActiva;
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (resp.requiere2fa) {
        _esperando2fa = true;
        _pendingCorreo = correo;
        _demoOtp = resp.demoOtp;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      // Si inició sesión directamente con token
      if (resp.token != null) {
        await _guardarSesion(resp, plataforma);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verificar2fa({
    required String codigoOtp,
    required String plataforma,
  }) async {
    if (_pendingCorreo == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final req = Verificar2faRequest(
        correo: _pendingCorreo!,
        codigoOtp: codigoOtp,
        plataforma: plataforma,
        forzarCierreSesion: true,
      );

      final resp = await authRepository.verificar2fa(req);

      if (resp.token != null) {
        await _guardarSesion(resp, plataforma);
        _esperando2fa = false;
        _pendingCorreo = null;
        _demoOtp = null;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _guardarSesion(LoginResponse resp, String plataforma) async {
    _userSession = UserSession(
      usuarioId: resp.usuarioId ?? 0,
      clienteId: resp.clienteId,
      correo: resp.correo ?? _pendingCorreo ?? '',
      rol: resp.rol ?? 2,
      token: resp.token!,
      plataforma: plataforma,
    );

    await storageService.saveToken(resp.token!);
    await storageService.saveUserSession(jsonEncode(_userSession!.toJson()));
    await storageService.savePlataforma(plataforma);
    _iniciarMonitoreoSesion();
  }

  Future<void> logout() async {
    _detenerMonitoreoSesion();
    _isLoading = true;
    notifyListeners();

    await authRepository.logout();
    await storageService.clearAll();
    _userSession = null;
    _esperando2fa = false;
    _pendingCorreo = null;
    _demoOtp = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> verificarCorreoDisponible(String correo) async {
    return authRepository.verificarCorreoDisponible(correo);
  }

  Future<String?> registrarCliente(ClienteRegistroRequest request) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await authRepository.registrarCliente(request);
      _isLoading = false;
      notifyListeners();
      final cuenta = response['numeroCuenta'] ?? response['id'] ?? 'creada exitosamente';
      return cuenta.toString();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> reenviar2fa({required String plataforma}) async {
    if (_pendingCorreo == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await authRepository.reenviar2fa(_pendingCorreo!, plataforma);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void cancelar2fa() {
    _esperando2fa = false;
    _pendingCorreo = null;
    _demoOtp = null;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _detenerMonitoreoSesion();
    super.dispose();
  }
}


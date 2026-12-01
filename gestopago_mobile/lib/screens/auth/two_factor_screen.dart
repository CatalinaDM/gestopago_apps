import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';

class TwoFactorScreen extends StatefulWidget {
  const TwoFactorScreen({super.key});

  @override
  State<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends State<TwoFactorScreen> {
  final TextEditingController _otpController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Timer? _timer;
  int _segundosRestantes = 90; // 1 minuto y medio de validez (90s)
  bool _isReenviando = false;

  @override
  void initState() {
    super.initState();
    _iniciarTemporizador();
  }

  void _iniciarTemporizador() {
    _timer?.cancel();
    setState(() => _segundosRestantes = 90);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_segundosRestantes > 0) {
        setState(() => _segundosRestantes--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  String get _tiempoFormateado {
    final minutos = (_segundosRestantes ~/ 60).toString().padLeft(2, '0');
    final segundos = (_segundosRestantes % 60).toString().padLeft(2, '0');
    return '$minutos:$segundos';
  }

  Future<void> _pegarCodigo() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final texto = data?.text ?? '';
    final digitos = texto.replaceAll(RegExp(r'\D'), '');
    if (digitos.isEmpty) {
      if (!mounted) return;
      AppNotification.showWarning(context, message: 'No se encontró un código numérico en el portapapeles');
      return;
    }
    final codigo = digitos.length > 6 ? digitos.substring(0, 6) : digitos;
    _otpController.text = codigo;
    _otpController.selection = TextSelection.fromPosition(TextPosition(offset: codigo.length));
  }

  void _onVerificar() async {
    if (_segundosRestantes <= 0) {
      AppNotification.showWarning(context, message: 'El código ha expirado. Por favor solicita uno nuevo.');
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.verificar2fa(
      codigoOtp: _otpController.text.trim(),
      plataforma: 'MOVIL',
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
    } else {
      AppNotification.showError(context, message: authProvider.errorMessage ?? 'Código 2FA incorrecto o expirado');
    }
  }

  void _onReenviarCodigo() async {
    setState(() => _isReenviando = true);
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.reenviar2fa(plataforma: 'MOVIL');
    setState(() => _isReenviando = false);

    if (!mounted) return;

    if (success) {
      _otpController.clear();
      _iniciarTemporizador();
      AppNotification.showSuccess(context, message: 'Nuevo código de seguridad enviado a tu correo');
    } else {
      AppNotification.showError(context, message: authProvider.errorMessage ?? 'Error al reenviar código');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Verificación en Dos Pasos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            authProvider.cancelar2fa();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD6E0DA)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.accent.withValues(alpha: 0.5), width: 1.5),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        size: 40,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Código de Seguridad',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ingresa el código de 6 dígitos que enviamos a:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    authProvider.pendingCorreo ?? 'tu correo registrado',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Indicador visual de Caducidad
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: _segundosRestantes > 0
                          ? AppColors.background
                          : AppColors.errorBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _segundosRestantes > 0
                            ? AppColors.border
                            : const Color(0xFFFECACA),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _segundosRestantes > 0 ? Icons.timer_outlined : Icons.error_outline,
                          color: _segundosRestantes > 0 ? AppColors.accentDark : AppColors.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _segundosRestantes > 0
                              ? 'Vigencia del código: $_tiempoFormateado'
                              : 'El código ha expirado',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: _segundosRestantes > 0 ? AppColors.primary : AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  TextFormField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 7,
                      color: AppColors.primary,
                    ),
                    decoration: InputDecoration(
                      hintText: '000000',
                      counterText: '',
                      prefixIcon: const Icon(Icons.lock_clock_outlined, color: AppColors.textMuted),
                      suffixIcon: TextButton.icon(
                        onPressed: _pegarCodigo,
                        icon: const Icon(Icons.content_paste_rounded, size: 16, color: AppColors.accentDark),
                        label: const Text(
                          'Pegar',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentDark),
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length != 6) {
                        return 'Ingresa los 6 dígitos del código 2FA';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: (authProvider.isLoading || _segundosRestantes <= 0)
                        ? null
                        : _onVerificar,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: authProvider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Verificar y Continuar', style: TextStyle(fontSize: 15.5)),
                  ),
                  const SizedBox(height: 14),

                  TextButton.icon(
                    onPressed: _isReenviando ? null : _onReenviarCodigo,
                    icon: _isReenviando
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(
                      _isReenviando
                          ? 'Enviando nuevo código...'
                          : 'Reenviar código a mi correo',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _segundosRestantes <= 0 ? AppColors.error : AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),

                  TextButton(
                    onPressed: () {
                      authProvider.cancelar2fa();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Volver al inicio de sesión', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

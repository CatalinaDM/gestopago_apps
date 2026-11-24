import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';

class WebTwoFactorScreen extends StatefulWidget {
  const WebTwoFactorScreen({super.key});

  @override
  State<WebTwoFactorScreen> createState() => _WebTwoFactorScreenState();
}

class _WebTwoFactorScreenState extends State<WebTwoFactorScreen> {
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

  void _onVerificar() async {
    if (_segundosRestantes <= 0) {
      AppNotification.showWarning(context, message: 'El código ha expirado. Por favor solicita uno nuevo.');
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.verificar2fa(
      codigoOtp: _otpController.text.trim(),
      plataforma: 'WEB',
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (route) => false);
    } else {
      AppNotification.showError(context, message: authProvider.errorMessage ?? 'Código 2FA incorrecto o expirado');
    }
  }

  void _onReenviarCodigo() async {
    setState(() => _isReenviando = true);
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.reenviar2fa(plataforma: 'WEB');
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
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(36),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.mark_email_read_outlined, size: 48, color: AppColors.accentDark),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Autenticación de Dos Factores',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Hemos enviado un código OTP de 6 dígitos a tu correo registrado (${authProvider.pendingCorreo ?? 'tu cuenta'}).',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                      ),
                      const SizedBox(height: 18),

                      // Indicador visual de Caducidad y Temporizador
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: _segundosRestantes > 0
                              ? AppColors.surfaceVariant
                              : AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _segundosRestantes > 0
                                ? AppColors.accent.withValues(alpha: 0.4)
                                : AppColors.error,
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
                                  ? 'El código caduca en: $_tiempoFormateado'
                                  : 'El código ha expirado',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _segundosRestantes > 0 ? AppColors.primary : AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      TextFormField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 8, color: AppColors.primary),
                        decoration: const InputDecoration(
                          hintText: '000000',
                          counterText: '',
                          prefixIcon: Icon(Icons.lock_clock_outlined),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length != 6) return 'Ingresa los 6 dígitos';
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: (authProvider.isLoading || _segundosRestantes <= 0)
                            ? null
                            : _onVerificar,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                        child: authProvider.isLoading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Verificar y Acceder', style: TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(height: 12),

                      // Reenviar código
                      TextButton.icon(
                        onPressed: _isReenviando ? null : _onReenviarCodigo,
                        icon: _isReenviando
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.refresh, size: 16),
                        label: Text(
                          _isReenviando ? 'Enviando nuevo código...' : 'Reenviar código a mi correo',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _segundosRestantes <= 0 ? AppColors.error : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),

                      TextButton(
                        onPressed: () {
                          authProvider.cancelar2fa();
                          Navigator.of(context).pop();
                        },
                        child: const Text('Volver al Login', style: TextStyle(color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

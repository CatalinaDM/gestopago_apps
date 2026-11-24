import 'dart:async';
import 'package:flutter/material.dart';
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
      appBar: AppBar(
        title: const Text('Autenticación de 2 Factores'),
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.mark_email_read_outlined,
                      size: 54,
                      color: AppColors.accentDark,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Ingresa tu Código 2FA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Hemos enviado un código OTP de 6 dígitos a ${authProvider.pendingCorreo ?? 'tu correo registrado'}.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),

                // Indicador visual de Caducidad y Temporizador
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: _segundosRestantes > 0
                        ? AppColors.surfaceVariant
                        : AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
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
                        _segundosRestantes > 0
                            ? Icons.timer_outlined
                            : Icons.error_outline,
                        color: _segundosRestantes > 0
                            ? AppColors.accentDark
                            : AppColors.error,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _segundosRestantes > 0
                            ? 'El código caduca en: $_tiempoFormateado'
                            : 'El código ha expirado',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _segundosRestantes > 0
                              ? AppColors.primary
                              : AppColors.error,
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
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                    color: AppColors.primary,
                  ),
                  decoration: const InputDecoration(
                    hintText: '000000',
                    counterText: '',
                    prefixIcon: Icon(Icons.lock_clock_outlined, color: AppColors.textMuted),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length != 6) {
                      return 'Ingresa los 6 dígitos del código 2FA';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 28),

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
                      : const Text('Verificar y Continuar', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 16),

                // Botón de reenvío con indicador de carga
                TextButton.icon(
                  onPressed: _isReenviando ? null : _onReenviarCodigo,
                  icon: _isReenviando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 18),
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
                const SizedBox(height: 8),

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
    );
  }
}

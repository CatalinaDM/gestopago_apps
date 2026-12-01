import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      body: Stack(
        children: [
          // Fondo Verde Bosque Profundo consistente con Login y Registro
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.sage.withValues(alpha: 0.14)),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -60,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accent.withValues(alpha: 0.08)),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.30),
                        blurRadius: 34,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Encabezado curvo orgánico GestoPago
                      Stack(
                        children: [
                          ClipPath(
                            clipper: _TwoFaWaveClipper(),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(26, 22, 26, 40),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.primary, AppColors.primaryLight],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.verified_user_outlined, color: AppColors.accentLight, size: 24),
                                  ),
                                  const SizedBox(width: 14),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Verificación en Dos Pasos',
                                          style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'GestoPago · Acceso Seguro',
                                          style: TextStyle(color: AppColors.accent, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(painter: _TwoFaWavePainter()),
                            ),
                          ),
                        ],
                      ),

                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Ingresa el código de 6 dígitos que enviamos a:',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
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

                            // Indicador de tiempo restante
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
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
                                    size: 19,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _segundosRestantes > 0
                                        ? 'Vigencia del código: $_tiempoFormateado'
                                        : 'El código ha expirado',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: _segundosRestantes > 0 ? AppColors.primary : AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),

                            // Campo OTP con botón Pegar código
                            TextFormField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 8,
                                color: AppColors.primary,
                              ),
                              decoration: InputDecoration(
                                hintText: '000000',
                                counterText: '',
                                prefixIcon: const Icon(Icons.lock_clock_outlined, color: AppColors.textMuted),
                                suffixIcon: Tooltip(
                                  message: 'Pegar código del portapapeles',
                                  child: TextButton.icon(
                                    onPressed: _pegarCodigo,
                                    icon: const Icon(Icons.content_paste_rounded, size: 16, color: AppColors.accentDark),
                                    label: const Text(
                                      'Pegar',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentDark),
                                    ),
                                  ),
                                ),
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
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text('Verificar y Acceder', style: TextStyle(fontSize: 15.5)),
                            ),
                            const SizedBox(height: 14),

                            TextButton.icon(
                              onPressed: _isReenviando ? null : _onReenviarCodigo,
                              icon: _isReenviando
                                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Icon(Icons.refresh_rounded, size: 17),
                              label: Text(
                                _isReenviando ? 'Enviando nuevo código...' : 'Reenviar código a mi correo',
                                style: TextStyle(
                                  fontSize: 13,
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
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TwoFaWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 20);
    path.cubicTo(
      size.width * 0.30,
      size.height + 8,
      size.width * 0.68,
      size.height - 36,
      size.width,
      size.height - 12,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _TwoFaWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.sage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final path = Path();
    path.moveTo(0, size.height - 20);
    path.cubicTo(
      size.width * 0.30,
      size.height + 8,
      size.width * 0.68,
      size.height - 36,
      size.width,
      size.height - 12,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

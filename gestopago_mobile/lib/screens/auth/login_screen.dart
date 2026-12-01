import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import '../../widgets/session_conflict_dialog.dart';
import 'two_factor_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin({bool forzarCierre = false}) async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      correo: _correoController.text.trim(),
      password: _passwordController.text,
      plataforma: 'MOVIL',
      forzarCierreSesion: forzarCierre,
    );

    if (!mounted) return;

    if (authProvider.requiereConfirmacionCierre) {
      _mostrarDialogoConflicto(authProvider.plataformaEnConflicto ?? 'WEB');
      return;
    }

    if (success && authProvider.esperando2fa) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TwoFactorScreen()),
      );
    } else if (success && authProvider.isAuthenticated) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else if (!success && authProvider.errorMessage != null) {
      AppNotification.showError(context, message: authProvider.errorMessage!);
    }
  }

  void _mostrarDialogoConflicto(String plataforma) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => SessionConflictDialog(
        plataformaActiva: plataforma,
        onConfirm: () {
          Navigator.of(ctx).pop();
          _onLogin(forzarCierre: true);
        },
        onCancel: () {
          Navigator.of(ctx).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: AppColors.sage.withValues(alpha: 0.45), width: 1.2),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: const BorderSide(color: AppColors.accentLight, width: 1.8),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: const BorderSide(color: Color(0xFFF87171), width: 1.4),
    );

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // Fondo Verde Bosque Profundo (AppColors)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight, AppColors.primaryDark],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Círculo decorativo sutil en tono salvia
          Positioned(
            bottom: -70,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.sage.withValues(alpha: 0.14),
                ),
              ),
            ),
          ),

          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Encabezado blanco con curva orgánica en S y trazo salvia
                Stack(
                  children: [
                    ClipPath(
                      clipper: _MobileWaveClipper(),
                      child: Container(
                        width: double.infinity,
                        color: AppColors.surface,
                        padding: EdgeInsets.fromLTRB(
                          24,
                          MediaQuery.of(context).padding.top + 32,
                          24,
                          64,
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.22),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet_rounded,
                                size: 36,
                                color: AppColors.accentLight,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'GestoPago',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Pagos de Servicios y Comercio Digital',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(painter: _MobileWaveAccentPainter()),
                      ),
                    ),
                  ],
                ),

                // Formulario sobre el Verde Bosque Profundo
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 10, 26, 32),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.disabled,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Iniciar Sesión',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Accede de forma segura a tu cuenta digital',
                          style: TextStyle(fontSize: 13, color: AppColors.accent),
                        ),
                        const SizedBox(height: 24),

                        const Padding(
                          padding: EdgeInsets.only(left: 12, bottom: 6),
                          child: Text(
                            'Correo Electrónico',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.accentLight),
                          ),
                        ),
                        TextFormField(
                          controller: _correoController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          cursorColor: AppColors.accentLight,
                          decoration: InputDecoration(
                            hintText: 'ejemplo@correo.com',
                            hintStyle: TextStyle(color: AppColors.accent.withValues(alpha: 0.65), fontSize: 13.5),
                            filled: true,
                            fillColor: AppColors.primaryDark,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Icon(Icons.email_outlined, color: AppColors.accent, size: 19),
                            ),
                            border: inputBorder,
                            enabledBorder: inputBorder,
                            focusedBorder: focusedBorder,
                            errorBorder: errorBorder,
                            focusedErrorBorder: errorBorder,
                            errorStyle: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'El correo electrónico es obligatorio';
                            final emailRegex = RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
                            if (!emailRegex.hasMatch(val.trim())) return 'Ingresa un correo electrónico válido';
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        const Padding(
                          padding: EdgeInsets.only(left: 12, bottom: 6),
                          child: Text(
                            'Contraseña',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.accentLight),
                          ),
                        ),
                        TextFormField(
                          controller: _passwordController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          obscureText: _obscurePassword,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          cursorColor: AppColors.accentLight,
                          decoration: InputDecoration(
                            hintText: '••••••••',
                            hintStyle: TextStyle(color: AppColors.accent.withValues(alpha: 0.65), fontSize: 13.5),
                            filled: true,
                            fillColor: AppColors.primaryDark,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Icon(Icons.lock_outline_rounded, color: AppColors.accent, size: 19),
                            ),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  color: AppColors.accent,
                                  size: 19,
                                ),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            border: inputBorder,
                            enabledBorder: inputBorder,
                            focusedBorder: focusedBorder,
                            errorBorder: errorBorder,
                            focusedErrorBorder: errorBorder,
                            errorStyle: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) return 'La contraseña es obligatoria';
                            if (val.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
                            return null;
                          },
                        ),
                        const SizedBox(height: 28),

                        SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: authProvider.isLoading ? null : () => _onLogin(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.sage,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: AppColors.sage.withValues(alpha: 0.45),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                              textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                            ),
                            child: authProvider.isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                  )
                                : const Text('Iniciar Sesión'),
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              '¿No tienes una cuenta?',
                              style: TextStyle(fontSize: 13, color: AppColors.accent),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pushNamed('/registro');
                              },
                              child: const Text(
                                'Crear cuenta',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.accentLight),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shield_outlined, size: 15, color: AppColors.accentLight),
                            SizedBox(width: 6),
                            Text(
                              'Protegido con 2FA y sesión única',
                              style: TextStyle(fontSize: 11.5, color: AppColors.accent),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Curva orgánica en S que separa el encabezado blanco del fondo Verde Bosque
class _MobileWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 34);
    path.cubicTo(
      size.width * 0.30,
      size.height + 16,
      size.width * 0.68,
      size.height - 64,
      size.width,
      size.height - 20,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _MobileWaveAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.sage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final path = Path();
    path.moveTo(0, size.height - 34);
    path.cubicTo(
      size.width * 0.30,
      size.height + 16,
      size.width * 0.68,
      size.height - 64,
      size.width,
      size.height - 20,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

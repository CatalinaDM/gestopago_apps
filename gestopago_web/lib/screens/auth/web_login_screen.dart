import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import '../../widgets/web_session_conflict_dialog.dart';
import 'web_two_factor_screen.dart';

class WebLoginScreen extends StatefulWidget {
  const WebLoginScreen({super.key});

  @override
  State<WebLoginScreen> createState() => _WebLoginScreenState();
}

class _WebLoginScreenState extends State<WebLoginScreen> {
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscure = true;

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
      plataforma: 'WEB',
      forzarCierreSesion: forzarCierre,
    );

    if (!mounted) return;

    if (authProvider.requiereConfirmacionCierre) {
      _mostrarDialogoConflicto(authProvider.plataformaEnConflicto ?? 'MOVIL');
      return;
    }

    if (success && authProvider.esperando2fa) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const WebTwoFactorScreen()),
      );
    } else if (success && authProvider.isAuthenticated) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    } else if (!success && authProvider.errorMessage != null) {
      AppNotification.showError(context, message: authProvider.errorMessage!);
    }
  }

  void _mostrarDialogoConflicto(String plataforma) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => WebSessionConflictDialog(
        plataformaActiva: plataforma,
        onConfirm: () {
          Navigator.of(ctx).pop();
          _onLogin(forzarCierre: true);
        },
        onCancel: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // Fondo corporativo Verde Bosque Profundo (AppColors)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Círculos decorativos translúcidos en tonos salvia y pino
          Positioned(
            top: -90,
            right: -60,
            child: _bgCircle(320, AppColors.sage.withValues(alpha: 0.14)),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: _bgCircle(360, AppColors.accent.withValues(alpha: 0.08)),
          ),
          Positioned(
            top: 90,
            left: 110,
            child: _bgCircle(110, AppColors.accentLight.withValues(alpha: 0.08)),
          ),
          Positioned(
            bottom: 80,
            right: 120,
            child: _bgCircle(90, AppColors.sage.withValues(alpha: 0.12)),
          ),

          // Contenido centrado con tarjeta curva dividida
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool isWide = constraints.maxWidth >= 780;
                  return isWide
                      ? _buildWideSplitCard(authProvider)
                      : _buildCompactCurvedCard(authProvider);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bgCircle(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }

  /// Versión escritorio/tablet: tarjeta horizontal dividida por una curva orgánica en S
  Widget _buildWideSplitCard(AuthProvider authProvider) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 960),
      child: Container(
        height: 585,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.32),
              blurRadius: 42,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Fondo derecho (Verde Bosque Profundo -> Pino Ejecutivo)
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            ),

            // Panel izquierdo blanco/mineral recortado con curva orgánica en S
            Positioned.fill(
              child: ClipPath(
                clipper: _LoginSCurveClipper(),
                child: Container(
                  color: AppColors.surface,
                  child: Stack(
                    children: [
                      // Manchas orgánicas muy sutiles en tonos salvia/mineral
                      Positioned(
                        top: 90,
                        left: 50,
                        child: _bgCircle(240, AppColors.accentLight.withValues(alpha: 0.55)),
                      ),
                      Positioned(
                        bottom: 70,
                        left: 160,
                        child: _bgCircle(150, AppColors.accent.withValues(alpha: 0.22)),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Trazo fino salvia siguiendo suavemente la curva orgánica
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _LoginSCurveAccentPainter(),
                ),
              ),
            ),

            // Contenido de ambas columnas
            Row(
              children: [
                // Columna Izquierda: Identidad y tarjeta visual GestoPago
                Expanded(
                  flex: 43,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(34, 30, 56, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Logo superior izquierdo
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet_rounded,
                                size: 22,
                                color: AppColors.accentLight,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'GestoPago',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                Text(
                                  'PORTAL FINANCIERO DIGITAL',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.pine,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const Spacer(),

                        // Elemento visual central corporativo
                        _buildShowcaseGraphic(),

                        const Spacer(),

                        // Pie izquierdo
                        const Text(
                          '© 2026 GestoPago · Plataforma Segura',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Columna Derecha: Formulario de Acceso sobre Verde Bosque
                Expanded(
                  flex: 57,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(68, 40, 48, 30),
                    child: _buildDarkFormContent(authProvider),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Versión compacta para pantallas angostas: curva horizontal en el encabezado
  Widget _buildCompactCurvedCard(AuthProvider authProvider) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDark],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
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
            // Encabezado blanco con curva orgánica hacia el verde bosque
            Stack(
              children: [
                ClipPath(
                  clipper: _TopWaveClipper(),
                  child: Container(
                    width: double.infinity,
                    color: AppColors.surface,
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 46),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            size: 30,
                            color: AppColors.accentLight,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'GestoPago',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const Text(
                          'Pagos de Servicios y Comercio Digital',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _TopWaveAccentPainter()),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 30),
              child: _buildDarkFormContent(authProvider, compact: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShowcaseGraphic() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tarjeta digital minimalista en Verde Bosque y Pino
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.pine],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.sage.withValues(alpha: 0.45), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.18),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'CUENTA DIGITAL',
                      style: TextStyle(
                        color: AppColors.accentLight,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                  const Icon(Icons.contactless_rounded, color: Colors.white60, size: 22),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                '••••  ••••  4820',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                  letterSpacing: 2.2,
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pagos · Recargas · Transferencias',
                    style: TextStyle(color: AppColors.accent, fontSize: 11.5),
                  ),
                  Icon(Icons.verified_user_rounded, color: AppColors.accentLight, size: 18),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Gestiona tus pagos con seguridad y control total.',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            height: 1.3,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 14),
        _featureRow(Icons.bolt_rounded, 'Pagos de servicios y recargas en tiempo real'),
        const SizedBox(height: 8),
        _featureRow(Icons.lock_outline_rounded, 'Autenticación 2FA y NIP personal de 4 dígitos'),
        const SizedBox(height: 8),
        _featureRow(Icons.credit_score_rounded, 'Enciende o apaga tu tarjeta cuando lo necesites'),
      ],
    );
  }

  Widget _featureRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColors.accentLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: AppColors.pine),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildDarkFormContent(AuthProvider authProvider, {bool compact = false}) {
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

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.disabled,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact) const Spacer(),
          const Text(
            'Iniciar Sesión',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ingresa tus credenciales para acceder a tu cuenta',
            style: TextStyle(fontSize: 13, color: AppColors.accent),
          ),
          const SizedBox(height: 28),

          const Padding(
            padding: EdgeInsets.only(left: 12, bottom: 6),
            child: Text(
              'Correo Electrónico',
              style: TextStyle(color: AppColors.accentLight, fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
          TextFormField(
            controller: _correoController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            cursorColor: AppColors.accentLight,
            decoration: InputDecoration(
              hintText: 'usuario@correo.com',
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
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'El correo electrónico es obligatorio';
              final emailRegex = RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
              if (!emailRegex.hasMatch(v.trim())) return 'Ingresa un correo electrónico válido';
              return null;
            },
          ),
          const SizedBox(height: 18),

          const Padding(
            padding: EdgeInsets.only(left: 12, bottom: 6),
            child: Text(
              'Contraseña',
              style: TextStyle(color: AppColors.accentLight, fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
          TextFormField(
            controller: _passwordController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            obscureText: _obscure,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            cursorColor: AppColors.accentLight,
            onFieldSubmitted: (_) => authProvider.isLoading ? null : _onLogin(),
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
                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppColors.accent,
                    size: 19,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              border: inputBorder,
              enabledBorder: inputBorder,
              focusedBorder: focusedBorder,
              errorBorder: errorBorder,
              focusedErrorBorder: errorBorder,
              errorStyle: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'La contraseña es obligatoria';
              if (v.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
              return null;
            },
          ),
          const SizedBox(height: 28),

          // Botón principal en Salvia Refinada / Acento Claro de la app
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: authProvider.isLoading ? null : () => _onLogin(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sage,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.sage.withValues(alpha: 0.45),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.1),
              ),
              child: authProvider.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                    )
                  : const Text('Ingresar a la Plataforma'),
            ),
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '¿No tienes una cuenta?',
                style: TextStyle(fontSize: 13, color: AppColors.accent),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pushNamed('/registro'),
                child: const Text(
                  'Crear cuenta digital',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.accentLight),
                ),
              ),
            ],
          ),

          if (!compact) const Spacer(),
          const SizedBox(height: 10),

          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shield_outlined, size: 15, color: AppColors.accentLight),
              SizedBox(width: 6),
              Text(
                'Protegido con verificación 2FA y sesión única',
                style: TextStyle(fontSize: 11.5, color: AppColors.accent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Curva orgánica vertical en S que divide el lado blanco del lado Verde Bosque
class _LoginSCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(size.width * 0.39, 0);
    path.cubicTo(
      size.width * 0.39,
      size.height * 0.25,
      size.width * 0.49,
      size.height * 0.34,
      size.width * 0.47,
      size.height * 0.58,
    );
    path.cubicTo(
      size.width * 0.45,
      size.height * 0.80,
      size.width * 0.39,
      size.height * 0.88,
      size.width * 0.41,
      size.height,
    );
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Línea sutil salvia que resalta el contorno de la curva en S
class _LoginSCurveAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final path = Path();
    path.moveTo(size.width * 0.39, 0);
    path.cubicTo(
      size.width * 0.39,
      size.height * 0.25,
      size.width * 0.49,
      size.height * 0.34,
      size.width * 0.47,
      size.height * 0.58,
    );
    path.cubicTo(
      size.width * 0.45,
      size.height * 0.80,
      size.width * 0.39,
      size.height * 0.88,
      size.width * 0.41,
      size.height,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Curva orgánica horizontal para la vista compacta (pantallas estrechas)
class _TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 26);
    path.cubicTo(
      size.width * 0.28,
      size.height + 12,
      size.width * 0.68,
      size.height - 54,
      size.width,
      size.height - 16,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _TopWaveAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.sage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final path = Path();
    path.moveTo(0, size.height - 26);
    path.cubicTo(
      size.width * 0.28,
      size.height + 12,
      size.width * 0.68,
      size.height - 54,
      size.width,
      size.height - 16,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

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

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Fondo superior formal en azul marino
          Container(
            height: 250,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, Color(0xFF133457)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border(
                bottom: BorderSide(color: AppColors.accent, width: 3),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Identidad superior
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            size: 40,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'GestoPago',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Plataforma de Pagos de Servicios y Comercio Digital',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, color: Color(0xFFCBD5E1)),
                      ),
                      const SizedBox(height: 26),

                      // Tarjeta de inicio de sesión
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Iniciar Sesión',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Accede de forma segura a tu cuenta digital',
                                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 22),

                              const Text(
                                'Correo Electrónico',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _correoController,
                                autovalidateMode: AutovalidateMode.onUserInteraction,
                                keyboardType: TextInputType.emailAddress,
                                inputFormatters: AppInputFormatters.email,
                                decoration: const InputDecoration(
                                  hintText: 'ejemplo@correo.com',
                                  prefixIcon: Icon(Icons.email_outlined, color: AppColors.textMuted),
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) return 'El correo electrónico es obligatorio';
                                  if (val.startsWith(' ') || val.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                  if (val.trim().length > 100) return 'No debe exceder 100 caracteres';
                                  if (!RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$').hasMatch(val.trim())) {
                                    return 'Formato de correo inválido (ej. usuario@dominio.com)';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 18),

                              const Text(
                                'Contraseña',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _passwordController,
                                autovalidateMode: AutovalidateMode.onUserInteraction,
                                obscureText: _obscurePassword,
                                inputFormatters: AppInputFormatters.password,
                                decoration: InputDecoration(
                                  hintText: '••••••••',
                                  prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textMuted),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      color: AppColors.textMuted,
                                    ),
                                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                  ),
                                ),
                                validator: (val) {
                                  if (val == null || val.isEmpty) return 'La contraseña es obligatoria';
                                  if (val.length < 8) return 'Debe tener al menos 8 caracteres';
                                  if (!RegExp(r'[A-Z]').hasMatch(val)) return 'Falta al menos una letra mayúscula (A-Z)';
                                  if (!RegExp(r'[a-z]').hasMatch(val)) return 'Falta al menos una letra minúscula (a-z)';
                                  if (!RegExp(r'\d').hasMatch(val)) return 'Falta al menos un número (0-9)';
                                  if (!RegExp(r'[@$!%*?&._\-#]').hasMatch(val)) {
                                    return 'Falta un carácter especial (@, \$, !, %, *, ?, &, ., _, -, #)';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 26),

                              ElevatedButton(
                                onPressed: authProvider.isLoading ? null : () => _onLogin(),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  backgroundColor: AppColors.primary,
                                ),
                                child: authProvider.isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : const Text('Iniciar Sesión', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(height: 14),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    '¿No tienes una cuenta?',
                                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pushNamed('/registro');
                                    },
                                    child: const Text(
                                      'Crear cuenta',
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.accentDark),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 22, color: AppColors.border),

                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.shield_outlined, size: 15, color: AppColors.accentDark),
                                  SizedBox(width: 6),
                                  Text(
                                    'Protegido con 2FA y sesión única',
                                    style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFE9EFF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Banner corporativo superior
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 26),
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
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              size: 36,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'GestoPago',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Portal de Pagos de Servicios y Comercio Digital',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12.5, color: Color(0xFFCBD5E1)),
                          ),
                        ],
                      ),
                    ),

                    // Formulario
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Iniciar Sesión',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Ingresa tus credenciales para acceder a tu cuenta',
                              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 22),

                            const Text(
                              'Correo Electrónico',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _correoController,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              keyboardType: TextInputType.emailAddress,
                              inputFormatters: AppInputFormatters.email,
                              decoration: const InputDecoration(
                                hintText: 'usuario@correo.com',
                                prefixIcon: Icon(Icons.email_outlined, color: AppColors.textMuted),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'El correo electrónico es obligatorio';
                                if (v.startsWith(' ') || v.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                if (v.trim().length > 100) return 'No debe exceder 100 caracteres';
                                if (!RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$').hasMatch(v.trim())) {
                                  return 'Formato de correo inválido (ej. usuario@dominio.com)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),

                            const Text(
                              'Contraseña',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _passwordController,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              obscureText: _obscure,
                              inputFormatters: AppInputFormatters.password,
                              decoration: InputDecoration(
                                hintText: '••••••••',
                                prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textMuted),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    color: AppColors.textMuted,
                                  ),
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'La contraseña es obligatoria';
                                if (v.length < 8) return 'Debe tener al menos 8 caracteres';
                                if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Falta al menos una letra mayúscula (A-Z)';
                                if (!RegExp(r'[a-z]').hasMatch(v)) return 'Falta al menos una letra minúscula (a-z)';
                                if (!RegExp(r'\d').hasMatch(v)) return 'Falta al menos un número (0-9)';
                                if (!RegExp(r'[@$!%*?&._\-#]').hasMatch(v)) {
                                  return 'Falta un carácter especial (@, \$, !, %, *, ?, &, ., _, -, #)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 26),

                            ElevatedButton(
                              onPressed: authProvider.isLoading ? null : () => _onLogin(),
                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                              child: authProvider.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text('Ingresar a la Plataforma', style: TextStyle(fontSize: 15)),
                            ),
                            const SizedBox(height: 16),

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
                                    'Crear cuenta digital',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.accentDark),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24, color: AppColors.border),

                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.shield_outlined, size: 15, color: AppColors.accentDark),
                                SizedBox(width: 6),
                                Text(
                                  'Protegido con verificación 2FA y sesión única',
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
      ),
    );
  }
}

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
  final TextEditingController _correoController = TextEditingController(text: 'mariana.gomez@correo.com');
  final TextEditingController _passwordController = TextEditingController(text: 'Password123!');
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
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              elevation: 6,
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
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.account_balance_wallet_rounded, size: 42, color: AppColors.accent),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'GestoPago Web',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Portal de Pagos de Servicios y Comercio Digital',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 32),

                      const Text('Correo Electrónico', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _correoController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'usuario@banco.com',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa tu correo' : null,
                      ),
                      const SizedBox(height: 18),

                      const Text('Contraseña', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => v == null || v.isEmpty ? 'Ingresa tu contraseña' : null,
                      ),
                      const SizedBox(height: 28),

                      ElevatedButton(
                        onPressed: authProvider.isLoading ? null : () => _onLogin(),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                        child: authProvider.isLoading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Ingresar a la Plataforma Web', style: TextStyle(fontSize: 15)),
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
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.accentDark),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shield_outlined, size: 16, color: AppColors.accentDark),
                          SizedBox(width: 6),
                          Text('Autenticación Segura con Sesión Centralizada', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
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


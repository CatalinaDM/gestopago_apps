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

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _onVerificar() async {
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Código 2FA incorrecto'),
          backgroundColor: AppColors.error,
        ),
      );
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
                        'Ingresa el código OTP de 6 dígitos enviado a tu correo o generado por el servidor para ${authProvider.pendingCorreo ?? 'tu cuenta'}.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                      ),
                      const SizedBox(height: 24),

                      if (authProvider.demoOtp != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.accent.withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_user_outlined, color: AppColors.accentDark),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Código OTP Generado:', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                    Text(
                                      authProvider.demoOtp!,
                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 4, color: AppColors.primary),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () => _otpController.text = authProvider.demoOtp!,
                                child: const Text('Auto-llenar', style: TextStyle(color: AppColors.accentDark, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),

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
                        onPressed: authProvider.isLoading ? null : _onVerificar,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                        child: authProvider.isLoading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Verificar y Acceder', style: TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(height: 12),

                      TextButton(
                        onPressed: () {
                          authProvider.cancelar2fa();
                          Navigator.of(context).pushReplacementNamed('/login');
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


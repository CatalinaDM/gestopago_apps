import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final pagoProvider = context.watch<PagoProvider>();
    final session = authProvider.userSession;
    final cuenta = pagoProvider.selectedCuenta;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Cuenta'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      session?.correo.isNotEmpty == true ? session!.correo[0].toUpperCase() : 'U',
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.accent),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                session?.correo ?? 'Usuario',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                session?.isAdmin == true ? 'Administrador' : 'Cliente Bancario',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.accentDark, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Información de la Cuenta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const Divider(height: 20, color: AppColors.border),
                      if (cuenta != null) ...[
                        _buildRow('Número de Cuenta', cuenta.numeroCuenta),
                        _buildRow('Saldo Disponible', CurrencyFormatter.formatMoney(cuenta.saldo)),
                        _buildRow('Estatus', cuenta.activo ? 'Activa' : 'Inactiva'),
                      ] else
                        const Text('No hay cuentas asociadas disponibles', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      _buildRow('Plataforma Activa', session?.plataforma ?? 'MOVIL'),
                      _buildRow('Seguridad 2FA', 'Habilitada (Servidor)'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Cerrar Sesión Segura'),
                onPressed: () async {
                  await authProvider.logout();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}


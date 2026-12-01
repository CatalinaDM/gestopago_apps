import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import '../admin/web_admin_clientes_view.dart';
import '../admin/web_admin_cuentas_view.dart';
import '../catalogo/web_catalogo_view.dart';
import '../historial/web_historial_view.dart';
import '../perfil/web_perfil_view.dart';

class WebDashboardLayout extends StatefulWidget {
  const WebDashboardLayout({super.key});

  @override
  State<WebDashboardLayout> createState() => _WebDashboardLayoutState();
}

class _WebDashboardLayoutState extends State<WebDashboardLayout> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  bool _mostrandoDialogoRevocacion = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PagoProvider>().cargarPerfilCompleto();
      context.read<AuthProvider>().verificarSesionActiva();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<AuthProvider>().verificarSesionActiva();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final pagoProvider = context.watch<PagoProvider>();
    final cuenta = pagoProvider.selectedCuenta;
    final perfil = pagoProvider.clientePerfil;
    final session = authProvider.userSession;
    final bool isAdmin = session?.isAdmin == true;
    final String initial = (perfil?.nombre.isNotEmpty == true)
        ? perfil!.nombre[0].toUpperCase()
        : ((session?.correo.isNotEmpty == true) ? session!.correo[0].toUpperCase() : 'U');

    final List<Widget> views = [
      const WebCatalogoView(),
      const WebHistorialView(),
      const WebPerfilView(),
      if (isAdmin) const WebAdminClientesView(),
      if (isAdmin) const WebAdminCuentasView(),
    ];

    final int safeIndex = _selectedIndex < views.length ? _selectedIndex : 0;

    if (authProvider.sessionRevokedMessage != null && !_mostrandoDialogoRevocacion) {
      _mostrandoDialogoRevocacion = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final msg = authProvider.sessionRevokedMessage ?? 'Tu sesión ha sido finalizada.';
        authProvider.limpiarAlertaSesionRevocada();
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.lock_person_outlined, color: AppColors.error),
                SizedBox(width: 8),
                Text('Sesión Finalizada'),
              ],
            ),
            content: Text(msg),
            actions: [
              ElevatedButton(
                onPressed: () {
                  _mostrandoDialogoRevocacion = false;
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                },
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // Sidebar Izquierdo Formal
          Container(
            width: 274,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 14, offset: Offset(2, 0)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Logo
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                        ),
                        child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.accent, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'GestoPago',
                            style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                          ),
                          Text(
                            isAdmin ? 'Portal Administrativo' : 'Portal Web',
                            style: const TextStyle(color: AppColors.accent, fontSize: 11.5, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white12, height: 1),

                // Tarjeta de Saldo de Cuenta (si el usuario tiene cuenta)
                if (cuenta != null)
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'SALDO DISPONIBLE',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.7,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: (cuenta.activo ? AppColors.accent : AppColors.error).withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                cuenta.activo ? 'Activa' : 'Apagada',
                                style: TextStyle(
                                  color: cuenta.activo ? AppColors.accent : const Color(0xFFFCA5A5),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          CurrencyFormatter.formatMoney(cuenta.saldo),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.credit_card_outlined, size: 14, color: AppColors.accent),
                            const SizedBox(width: 6),
                            Text(
                              'Cuenta •••• ${cuenta.numeroCuenta.substring(cuenta.numeroCuenta.length - 4)}',
                              style: const TextStyle(color: Color(0xFFD6E0DA), fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                // Menú Principal
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(20, 6, 20, 6),
                          child: Text(
                            'MENÚ PRINCIPAL',
                            style: TextStyle(color: AppColors.sage, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8),
                          ),
                        ),
                        _buildNavItem(
                          icon: Icons.storefront_outlined,
                          activeIcon: Icons.storefront_rounded,
                          label: 'Catálogo de Servicios',
                          index: 0,
                          safeIndex: safeIndex,
                        ),
                        _buildNavItem(
                          icon: Icons.receipt_long_outlined,
                          activeIcon: Icons.receipt_long_rounded,
                          label: 'Historial de Compras',
                          index: 1,
                          safeIndex: safeIndex,
                        ),
                        _buildNavItem(
                          icon: Icons.person_outline_rounded,
                          activeIcon: Icons.person_rounded,
                          label: 'Mi Perfil y Seguridad',
                          index: 2,
                          safeIndex: safeIndex,
                        ),

                        if (isAdmin) ...[
                          const Padding(
                            padding: EdgeInsets.fromLTRB(20, 16, 20, 6),
                            child: Text(
                              'ADMINISTRACIÓN',
                              style: TextStyle(color: AppColors.accent, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8),
                            ),
                          ),
                          _buildNavItem(
                            icon: Icons.groups_outlined,
                            activeIcon: Icons.groups_rounded,
                            label: 'Gestión de Clientes',
                            index: 3,
                            safeIndex: safeIndex,
                          ),
                          _buildNavItem(
                            icon: Icons.account_balance_outlined,
                            activeIcon: Icons.account_balance_rounded,
                            label: 'Cuentas y Usuarios',
                            index: 4,
                            safeIndex: safeIndex,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Usuario y Cerrar Sesión
                const Divider(color: Colors.white12, height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.accent.withValues(alpha: 0.2),
                            child: Text(
                              initial,
                              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  perfil != null ? perfil.saludoPersonalizado : (session?.correo ?? 'Usuario'),
                                  style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  isAdmin ? 'Administrador' : 'Sesión Web Segura',
                                  style: const TextStyle(color: AppColors.accent, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 16),
                        label: const Text('Cerrar Sesión', style: TextStyle(fontSize: 12.5)),
                        onPressed: () async {
                          await authProvider.logout();
                          if (context.mounted) {
                            context.read<PagoProvider>().limpiarEstado();
                            Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Área de Contenido Principal
          Expanded(
            child: IndexedStack(
              index: safeIndex,
              children: views,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required int safeIndex,
  }) {
    final isSelected = safeIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected ? Border.all(color: Colors.white.withValues(alpha: 0.14)) : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 3,
                height: 20,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Icon(isSelected ? activeIcon : icon, color: isSelected ? AppColors.accent : Colors.white70, size: 20),
            ],
          ),
          title: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13.5,
            ),
          ),
          onTap: () => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';

class WebAdminCuentasView extends StatefulWidget {
  const WebAdminCuentasView({super.key});

  @override
  State<WebAdminCuentasView> createState() => _WebAdminCuentasViewState();
}

class _WebAdminCuentasViewState extends State<WebAdminCuentasView> {
  final _buscarCuentaCtrl = TextEditingController();
  final _buscarUsuarioIdCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().cargarCuentasActivas();
    });
  }

  @override
  void dispose() {
    _buscarCuentaCtrl.dispose();
    _buscarUsuarioIdCtrl.dispose();
    super.dispose();
  }

  void _abrirDialogoDeposito(Cuenta cuenta) {
    final formKey = GlobalKey<FormState>();
    final montoCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final prov = ctx.watch<AdminProvider>();
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.add_card_rounded, color: AppColors.accent, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Depositar Saldo (Admin)', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                                Text('Cuenta: ${cuenta.numeroCuenta}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontFamily: 'monospace')),
                              ],
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(ctx).pop()),
                        ],
                      ),
                      const Divider(height: 24),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [200, 500, 1000, 5000]
                            .map((m) => ActionChip(
                                  label: Text('\$$m'),
                                  onPressed: () => setModalState(() => montoCtrl.text = m.toString()),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: montoCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Monto a depositar (MXN)',
                          prefixText: '\$ ',
                        ),
                        validator: (v) {
                          final n = double.tryParse(v?.trim() ?? '');
                          if (n == null || n <= 0) return 'Ingresa un monto mayor a \$0.00';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: prov.isSubmitting ? null : () => Navigator.of(ctx).pop(),
                            child: const Text('Cancelar'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: prov.isSubmitting
                                ? null
                                : () async {
                                    if (!formKey.currentState!.validate()) return;
                                    final monto = double.parse(montoCtrl.text.trim());
                                    final msg = await context.read<AdminProvider>().depositarCuenta(
                                          numeroCuenta: cuenta.numeroCuenta,
                                          monto: monto,
                                        );
                                    if (!ctx.mounted || !mounted) return;
                                    if (msg != null) {
                                      Navigator.of(ctx).pop();
                                      AppNotification.showSuccess(context, message: msg);
                                    } else {
                                      AppNotification.showError(context, message: context.read<AdminProvider>().errorMessage ?? 'Error al depositar');
                                    }
                                  },
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('Acreditar Saldo'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _consultarCuenta() async {
    final numCuenta = _buscarCuentaCtrl.text.trim();
    if (numCuenta.length != 10) {
      AppNotification.showWarning(context, message: 'Ingresa un número de cuenta de 10 dígitos');
      return;
    }
    final prov = context.read<AdminProvider>();
    final cuenta = await prov.consultarCuentaPorNumero(numCuenta);
    if (!mounted) return;
    if (cuenta == null && prov.errorMessage != null) {
      AppNotification.showError(context, message: prov.errorMessage!);
    }
  }

  Future<void> _consultarUsuario() async {
    final id = int.tryParse(_buscarUsuarioIdCtrl.text.trim());
    if (id == null || id <= 0) {
      AppNotification.showWarning(context, message: 'Ingresa un ID de usuario numérico válido');
      return;
    }
    final prov = context.read<AdminProvider>();
    final u = await prov.consultarUsuarioPorId(id);
    if (!mounted) return;
    if (u == null && prov.errorMessage != null) {
      AppNotification.showError(context, message: prov.errorMessage!);
    }
  }

  Future<void> _desbloquearUsuario(int id) async {
    final prov = context.read<AdminProvider>();
    final msg = await prov.desbloquearUsuario(id);
    if (!mounted) return;
    if (msg != null) {
      AppNotification.showSuccess(context, message: msg);
    } else {
      AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo desbloquear');
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final cuentas = adminProvider.cuentasActivas;
    final cuentaConsultada = adminProvider.cuentaConsultada;
    final usuarioConsultado = adminProvider.usuarioConsultado;
    final double saldoTotalSistema = cuentas.fold(0.0, (acc, c) => acc + c.saldo);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cuentas Bancarias y Desbloqueo de Usuarios',
                      style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.3),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Consulta cuentas activas, abona fondos, enciende/apaga tarjetas y desbloquea usuarios suspendidos',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: adminProvider.isLoadingCuentas ? null : () => adminProvider.cargarCuentasActivas(),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Actualizar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Dos herramientas puntuales: Consulta por No. Cuenta + Desbloqueo por ID de Usuario
          LayoutBuilder(
            builder: (ctx, constraints) {
              final bool twoCols = constraints.maxWidth >= 820;
              final cuentaCard = _buildConsultaCuentaCard(adminProvider, cuentaConsultada);
              final usuarioCard = _buildConsultaUsuarioCard(adminProvider, usuarioConsultado);
              if (twoCols) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: cuentaCard),
                    const SizedBox(width: 18),
                    Expanded(child: usuarioCard),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  cuentaCard,
                  const SizedBox(height: 16),
                  usuarioCard,
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // Catálogo de todas las cuentas activas (/cuentas/activas)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cuentas Activas del Sistema (${cuentas.length})',
                            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                          Text(
                            'Saldo acumulado en cuentas activas: ${CurrencyFormatter.formatMoney(saldoTotalSistema)} MXN',
                            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  if (adminProvider.isLoadingCuentas && cuentas.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (cuentas.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: Text('No hay cuentas activas registradas', style: TextStyle(color: AppColors.textSecondary))),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: cuentas.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (ctx, i) {
                        final c = cuentas[i];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.successBackground,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.credit_card_rounded, color: AppColors.success, size: 20),
                          ),
                          title: Text(
                            c.numeroCuenta,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'monospace', fontSize: 15, color: AppColors.primary),
                          ),
                          subtitle: Text(
                            'Cliente ID: ${c.clienteId ?? 'N/A'}${c.fechaCreacion != null ? ' · Creada: ${CurrencyFormatter.formatDate(c.fechaCreacion!).split(' ').first}' : ''}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${CurrencyFormatter.formatMoney(c.saldo)} MXN',
                                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.primary),
                              ),
                              const SizedBox(width: 14),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                                onPressed: () => _abrirDialogoDeposito(c),
                                icon: const Icon(Icons.add_rounded, size: 16),
                                label: const Text('Depositar', style: TextStyle(fontSize: 12.5)),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.error,
                                  side: const BorderSide(color: AppColors.error),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                ),
                                onPressed: () async {
                                  final prov = context.read<AdminProvider>();
                                  final res = await prov.cambiarEstadoCuenta(
                                        numeroCuenta: c.numeroCuenta,
                                        activo: false,
                                      );
                                  if (!mounted) return;
                                  if (res != null) {
                                    AppNotification.showSuccess(this.context, message: 'Cuenta ${c.numeroCuenta} apagada');
                                  } else {
                                    AppNotification.showError(this.context, message: prov.errorMessage ?? 'Error');
                                  }
                                },
                                child: const Text('Apagar', style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultaCuentaCard(AdminProvider prov, Cuenta? cuenta) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.manage_search_rounded, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text('Consultar Cuenta (Activa o Apagada)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscarCuentaCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Número de cuenta (10 dígitos)',
                      counterText: '',
                    ),
                    onSubmitted: (_) => _consultarCuenta(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: prov.isSubmitting ? null : _consultarCuenta,
                  child: const Text('Buscar'),
                ),
              ],
            ),
            if (cuenta != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(cuenta.numeroCuenta, style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'monospace', fontSize: 15, color: AppColors.primary)),
                        Text(
                          cuenta.activo ? 'ACTIVA' : 'APAGADA',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: cuenta.activo ? AppColors.success : AppColors.error),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Cliente ID: ${cuenta.clienteId ?? 'N/A'} · Saldo: ${CurrencyFormatter.formatMoney(cuenta.saldo)} MXN',
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: cuenta.activo ? () => _abrirDialogoDeposito(cuenta) : null,
                          icon: const Icon(Icons.add_card_rounded, size: 16),
                          label: const Text('Depositar'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final res = await context.read<AdminProvider>().cambiarEstadoCuenta(
                                  numeroCuenta: cuenta.numeroCuenta,
                                  activo: !cuenta.activo,
                                );
                            if (!mounted) return;
                            if (res != null) {
                              AppNotification.showSuccess(
                                context,
                                message: !cuenta.activo ? 'Cuenta encendida' : 'Cuenta apagada',
                              );
                            }
                          },
                          icon: Icon(cuenta.activo ? Icons.power_settings_new_rounded : Icons.check_circle_outline_rounded, size: 16),
                          label: Text(cuenta.activo ? 'Apagar Cuenta' : 'Encender Cuenta'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConsultaUsuarioCard(AdminProvider prov, UsuarioDetalle? u) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.lock_open_rounded, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text('Consultar y Desbloquear Usuario', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscarUsuarioIdCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'ID de Usuario'),
                    onSubmitted: (_) => _consultarUsuario(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: prov.isSubmitting ? null : _consultarUsuario,
                  child: const Text('Buscar'),
                ),
              ],
            ),
            if (u != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(u.correo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primary)),
                        ),
                        Text(
                          u.activo ? 'ACTIVO' : 'SUSPENDIDO',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: u.activo ? AppColors.success : AppColors.error),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'ID: #${u.id} · Rol: ${u.isAdmin ? 'Admin' : 'Cliente'} · Intentos fallidos: ${u.intentosFallidos}/3',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                      onPressed: prov.isSubmitting ? null : () => _desbloquearUsuario(u.id),
                      icon: const Icon(Icons.lock_open_rounded, size: 17),
                      label: const Text('Desbloquear / Reactivar Usuario'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

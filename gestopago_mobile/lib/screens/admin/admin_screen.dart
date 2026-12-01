import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import '../perfil/editar_cliente_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Filtros clientes
  final _filtroCtrl = TextEditingController();
  final _curpCtrl = TextEditingController();
  final _rfcCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cuentaFiltroCtrl = TextEditingController();
  bool? _soloActivos;
  bool _mostrarAvanzados = false;

  // Consulta puntual cuenta / usuario
  final _buscarCuentaCtrl = TextEditingController();
  final _buscarUsuarioIdCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _buscarClientes(pagina: 0);
      context.read<AdminProvider>().cargarCuentasActivas();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _filtroCtrl.dispose();
    _curpCtrl.dispose();
    _rfcCtrl.dispose();
    _emailCtrl.dispose();
    _cuentaFiltroCtrl.dispose();
    _buscarCuentaCtrl.dispose();
    _buscarUsuarioIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _buscarClientes({int pagina = 0}) async {
    await context.read<AdminProvider>().consultarClientes(
          ClienteConsultaFiltro(
            filtro: _filtroCtrl.text,
            curp: _curpCtrl.text,
            rfc: _rfcCtrl.text,
            email: _emailCtrl.text,
            numeroCuenta: _cuentaFiltroCtrl.text,
            soloActivos: _soloActivos,
            pagina: pagina,
            tamano: 10,
          ),
        );
  }

  void _abrirDeposito(Cuenta cuenta, {String? titular}) {
    final formKey = GlobalKey<FormState>();
    final montoCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Abonar Saldo (Admin)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary)),
                Text(
                  '${titular != null ? '$titular · ' : ''}Cuenta ${cuenta.numeroCuenta}',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                ),
                const Divider(height: 22),
                Wrap(
                  spacing: 8,
                  children: [200, 500, 1000, 5000]
                      .map((m) => ActionChip(
                            label: Text('\$$m'),
                            onPressed: () => montoCtrl.text = m.toString(),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: montoCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Monto a acreditar (MXN)', prefixText: '\$ '),
                  validator: (v) {
                    final n = double.tryParse(v?.trim() ?? '');
                    if (n == null || n <= 0) return 'Monto inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final monto = double.parse(montoCtrl.text.trim());
                    final prov = context.read<AdminProvider>();
                    final msg = await prov.depositarCuenta(numeroCuenta: cuenta.numeroCuenta, monto: monto);
                    if (!ctx.mounted || !mounted) return;
                    if (msg != null) {
                      Navigator.of(ctx).pop();
                      AppNotification.showSuccess(context, message: msg);
                    } else {
                      AppNotification.showError(context, message: prov.errorMessage ?? 'Error al depositar');
                    }
                  },
                  icon: const Icon(Icons.add_card_rounded, size: 18),
                  label: const Text('Acreditar Saldo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmarEstadoCliente(ClientePerfil c) {
    final darDeBaja = c.activo;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(darDeBaja ? 'Dar de Baja Cliente' : 'Reactivar Cliente'),
        content: Text(
          darDeBaja
              ? '¿Dar de baja a ${c.nombreCompleto}? Se desactivarán sus cuentas y acceso.'
              : '¿Reactivar a ${c.nombreCompleto} y restablecer su acceso y cuentas?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: darDeBaja ? AppColors.error : AppColors.success),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final prov = context.read<AdminProvider>();
              final msg = await prov.cambiarEstadoCliente(
                clienteId: c.id,
                accion: darDeBaja ? 'BAJA' : 'REACTIVAR',
              );
              if (!mounted) return;
              if (msg != null) {
                AppNotification.showSuccess(context, message: msg);
              } else {
                AppNotification.showError(context, message: prov.errorMessage ?? 'Error');
              }
            },
            child: Text(darDeBaja ? 'Confirmar Baja' : 'Reactivar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Administración'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.groups_outlined, size: 20), text: 'Clientes'),
            Tab(icon: Icon(Icons.account_balance_outlined, size: 20), text: 'Cuentas'),
            Tab(icon: Icon(Icons.lock_open_rounded, size: 20), text: 'Usuarios'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildClientesTab(adminProvider),
          _buildCuentasTab(adminProvider),
          _buildUsuariosTab(adminProvider),
        ],
      ),
    );
  }

  Widget _buildClientesTab(AdminProvider prov) {
    final pagina = prov.paginaClientes;
    final clientes = prov.clientes;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          color: AppColors.surface,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _filtroCtrl,
                      onSubmitted: (_) => _buscarClientes(pagina: 0),
                      decoration: const InputDecoration(
                        hintText: 'Buscar nombre, correo...',
                        prefixIcon: Icon(Icons.search_rounded, size: 20),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(_mostrarAvanzados ? Icons.expand_less : Icons.tune_rounded, color: AppColors.primary),
                    onPressed: () => setState(() => _mostrarAvanzados = !_mostrarAvanzados),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                    onPressed: () => _buscarClientes(pagina: 0),
                    child: const Text('Buscar'),
                  ),
                ],
              ),
              if (_mostrarAvanzados) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _curpCtrl,
                        decoration: const InputDecoration(labelText: 'CURP', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _rfcCtrl,
                        decoration: const InputDecoration(labelText: 'RFC', isDense: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cuentaFiltroCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(labelText: 'No. Cuenta', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<bool?>(
                        initialValue: _soloActivos,
                        decoration: const InputDecoration(labelText: 'Estado', isDense: true),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Todos')),
                          DropdownMenuItem(value: true, child: Text('Activos')),
                          DropdownMenuItem(value: false, child: Text('Inactivos')),
                        ],
                        onChanged: (v) {
                          setState(() => _soloActivos = v);
                          _buscarClientes(pagina: 0);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: prov.isLoadingClientes
              ? const Center(child: CircularProgressIndicator())
              : clientes.isEmpty
                  ? const Center(child: Text('No se encontraron clientes', style: TextStyle(color: AppColors.textSecondary)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: clientes.length,
                      itemBuilder: (ctx, i) {
                        final c = clientes[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '#${c.id} · ${c.nombreCompleto}',
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: c.activo ? AppColors.successBackground : AppColors.errorBackground,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        c.activo ? 'Activo' : 'Baja',
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.activo ? AppColors.success : AppColors.error),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('${c.email} · Tel: ${c.telefonoMovil ?? 'N/A'}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                Text('CURP: ${c.curp ?? 'N/A'}', style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace', color: AppColors.textSecondary)),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => EditarClienteScreen(
                                              perfil: c,
                                              titulo: 'Editar Cliente #${c.id}',
                                              onGuardar: (req) async {
                                                final res = await context.read<AdminProvider>().actualizarCliente(req);
                                                if (!mounted) return false;
                                                if (res != null) {
                                                  AppNotification.showSuccess(context, message: 'Cliente actualizado');
                                                  return true;
                                                }
                                                AppNotification.showError(context, message: context.read<AdminProvider>().errorMessage ?? 'Error');
                                                return false;
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.edit_outlined, size: 15),
                                      label: const Text('Editar', style: TextStyle(fontSize: 12)),
                                    ),
                                    if (c.usuarioId != null && c.usuarioBloqueado)
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.warning,
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        ),
                                        onPressed: () async {
                                          final msg = await context.read<AdminProvider>().desbloquearUsuario(c.usuarioId!);
                                          if (!mounted) return;
                                          if (msg != null) {
                                            AppNotification.showSuccess(context, message: msg);
                                          } else {
                                            AppNotification.showError(context, message: context.read<AdminProvider>().errorMessage ?? 'Error');
                                          }
                                        },
                                        icon: const Icon(Icons.lock_open_rounded, size: 15),
                                        label: const Text('Desbloquear', style: TextStyle(fontSize: 12)),
                                      ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: c.activo ? AppColors.error : AppColors.success,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      ),
                                      onPressed: () => _confirmarEstadoCliente(c),
                                      child: Text(c.activo ? 'Dar de Baja' : 'Reactivar', style: const TextStyle(fontSize: 12)),
                                    ),
                                  ],
                                ),
                                if (c.cuentas.isNotEmpty) ...[
                                  const Divider(height: 18),
                                  ...c.cuentas.map((cta) => Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(cta.numeroCuenta, style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'monospace', fontSize: 13)),
                                                Text(
                                                  '${CurrencyFormatter.formatMoney(cta.saldo)} · ${cta.activo ? 'Activa' : 'Apagada'}',
                                                  style: TextStyle(fontSize: 11.5, color: cta.activo ? AppColors.textSecondary : AppColors.error),
                                                ),
                                              ],
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: cta.activo ? () => _abrirDeposito(cta, titular: c.nombreCompleto) : null,
                                            child: const Text('Abonar'),
                                          ),
                                          Switch(
                                            value: cta.activo,
                                            activeThumbColor: AppColors.success,
                                            onChanged: (val) async {
                                              final res = await context.read<AdminProvider>().cambiarEstadoCuenta(numeroCuenta: cta.numeroCuenta, activo: val);
                                              if (!mounted) return;
                                              if (res != null) {
                                                AppNotification.showSuccess(context, message: val ? 'Cuenta encendida' : 'Cuenta apagada');
                                              }
                                            },
                                          ),
                                        ],
                                      )),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
        // Paginación
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          color: AppColors.surface,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pág. ${pagina.totalPages == 0 ? 0 : pagina.number + 1}/${pagina.totalPages} (${pagina.totalElements})',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: !pagina.first ? () => prov.irAPagina(pagina.number - 1) : null,
                    child: const Text('Anterior'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: (!pagina.last && pagina.totalPages > 0) ? () => prov.irAPagina(pagina.number + 1) : null,
                    child: const Text('Siguiente'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCuentasTab(AdminProvider prov) {
    final cuentas = prov.cuentasActivas;
    final consultada = prov.cuentaConsultada;

    return RefreshIndicator(
      onRefresh: () => prov.cargarCuentasActivas(),
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Consultar Cuenta por Número', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _buscarCuentaCtrl,
                          keyboardType: TextInputType.number,
                          maxLength: 10,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(labelText: 'No. Cuenta (10 dígitos)', counterText: '', isDense: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          final num = _buscarCuentaCtrl.text.trim();
                          if (num.length != 10) {
                            AppNotification.showWarning(context, message: 'Ingresa 10 dígitos');
                            return;
                          }
                          final res = await prov.consultarCuentaPorNumero(num);
                          if (!mounted) return;
                          if (res == null && prov.errorMessage != null) {
                            AppNotification.showError(context, message: prov.errorMessage!);
                          }
                        },
                        child: const Text('Buscar'),
                      ),
                    ],
                  ),
                  if (consultada != null) ...[
                    const Divider(height: 20),
                    Text('${consultada.numeroCuenta} · ${consultada.activo ? 'ACTIVA' : 'APAGADA'}',
                        style: TextStyle(fontWeight: FontWeight.w800, color: consultada.activo ? AppColors.primary : AppColors.error)),
                    Text('Saldo: ${CurrencyFormatter.formatMoney(consultada.saldo)} MXN · Cliente #${consultada.clienteId ?? 'N/A'}',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: consultada.activo ? () => _abrirDeposito(consultada) : null,
                          child: const Text('Depositar'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () async {
                            await prov.cambiarEstadoCuenta(numeroCuenta: consultada.numeroCuenta, activo: !consultada.activo);
                          },
                          child: Text(consultada.activo ? 'Apagar' : 'Encender'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Cuentas Activas (${cuentas.length})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.primary)),
          const SizedBox(height: 8),
          if (prov.isLoadingCuentas && cuentas.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else
            ...cuentas.map((c) => Card(
                  child: ListTile(
                    title: Text(c.numeroCuenta, style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'monospace')),
                    subtitle: Text('Cliente #${c.clienteId ?? 'N/A'} · ${CurrencyFormatter.formatMoney(c.saldo)} MXN'),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                      onPressed: () => _abrirDeposito(c),
                      child: const Text('Depositar', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Widget _buildUsuariosTab(AdminProvider prov) {
    final u = prov.usuarioConsultado;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Consultar y Desbloquear Usuario', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _buscarUsuarioIdCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(labelText: 'ID de Usuario', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        final id = int.tryParse(_buscarUsuarioIdCtrl.text.trim());
                        if (id == null || id <= 0) {
                          AppNotification.showWarning(context, message: 'Ingresa un ID válido');
                          return;
                        }
                        final res = await prov.consultarUsuarioPorId(id);
                        if (!mounted) return;
                        if (res == null && prov.errorMessage != null) {
                          AppNotification.showError(context, message: prov.errorMessage!);
                        }
                      },
                      child: const Text('Buscar'),
                    ),
                  ],
                ),
                if (u != null) ...[
                  const Divider(height: 22),
                  Text(u.correo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text('ID #${u.id} · ${u.isAdmin ? 'Admin' : 'Cliente'} · ${u.activo ? 'Activo' : 'Suspendido'} · Intentos: ${u.intentosFallidos}/3',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    onPressed: () async {
                      final msg = await prov.desbloquearUsuario(u.id);
                      if (!mounted) return;
                      if (msg != null) {
                        AppNotification.showSuccess(context, message: msg);
                      } else {
                        AppNotification.showError(context, message: prov.errorMessage ?? 'Error');
                      }
                    },
                    icon: const Icon(Icons.lock_open_rounded, size: 18),
                    label: const Text('Desbloquear / Reactivar Usuario'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

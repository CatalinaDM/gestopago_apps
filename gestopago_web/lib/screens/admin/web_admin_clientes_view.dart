import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import '../perfil/web_editar_cliente_dialog.dart';

class WebAdminClientesView extends StatefulWidget {
  const WebAdminClientesView({super.key});

  @override
  State<WebAdminClientesView> createState() => _WebAdminClientesViewState();
}

class _WebAdminClientesViewState extends State<WebAdminClientesView> {
  final _filtroCtrl = TextEditingController();
  final _curpCtrl = TextEditingController();
  final _rfcCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cuentaCtrl = TextEditingController();
  final _fechaInicioCtrl = TextEditingController();
  final _fechaFinCtrl = TextEditingController();

  bool? _soloActivos; // null = Todos, true = Activos, false = Inactivos
  int _tamanoPagina = 10;
  bool _mostrarFiltrosAvanzados = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _buscar(pagina: 0);
    });
  }

  @override
  void dispose() {
    _filtroCtrl.dispose();
    _curpCtrl.dispose();
    _rfcCtrl.dispose();
    _emailCtrl.dispose();
    _cuentaCtrl.dispose();
    _fechaInicioCtrl.dispose();
    _fechaFinCtrl.dispose();
    super.dispose();
  }

  Future<void> _buscar({int pagina = 0}) async {
    final filtro = ClienteConsultaFiltro(
      filtro: _filtroCtrl.text,
      curp: _curpCtrl.text,
      rfc: _rfcCtrl.text,
      email: _emailCtrl.text,
      numeroCuenta: _cuentaCtrl.text,
      fechaInicio: _fechaInicioCtrl.text,
      fechaFin: _fechaFinCtrl.text,
      soloActivos: _soloActivos,
      pagina: pagina,
      tamano: _tamanoPagina,
    );
    await context.read<AdminProvider>().consultarClientes(filtro);
  }

  void _limpiarFiltros() {
    _filtroCtrl.clear();
    _curpCtrl.clear();
    _rfcCtrl.clear();
    _emailCtrl.clear();
    _cuentaCtrl.clear();
    _fechaInicioCtrl.clear();
    _fechaFinCtrl.clear();
    setState(() {
      _soloActivos = null;
      _tamanoPagina = 10;
    });
    _buscar(pagina: 0);
  }

  Future<void> _pickFecha(TextEditingController ctrl) async {
    final inicial = DateTime.tryParse(ctrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      final y = picked.year.toString().padLeft(4, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      setState(() => ctrl.text = '$y-$m-$d');
    }
  }

  void _abrirEditarCliente(ClientePerfil cliente) {
    showDialog(
      context: context,
      builder: (_) => WebEditarClienteDialog(
        perfil: cliente,
        titulo: 'Editar Cliente #${cliente.id}',
        onGuardar: (req) async {
          final prov = context.read<AdminProvider>();
          final res = await prov.actualizarCliente(req);
          if (!mounted) return false;
          if (res != null) {
            AppNotification.showSuccess(context, message: 'Cliente actualizado correctamente');
            return true;
          } else {
            AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo actualizar el cliente');
            return false;
          }
        },
      ),
    );
  }

  void _confirmarCambioEstadoCliente(ClientePerfil cliente) {
    final darDeBaja = cliente.activo;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              darDeBaja ? Icons.person_off_outlined : Icons.person_add_alt_1_outlined,
              color: darDeBaja ? AppColors.error : AppColors.success,
            ),
            const SizedBox(width: 10),
            Text(darDeBaja ? 'Dar de Baja Cliente' : 'Reactivar Cliente'),
          ],
        ),
        content: Text(
          darDeBaja
              ? '¿Seguro que deseas dar de baja a ${cliente.nombreCompleto}?\n\nEsto desactivará en cascada su acceso de usuario y sus cuentas bancarias. Al intentar iniciar sesión se le indicará que contacte al administrador.'
              : '¿Deseas reactivar a ${cliente.nombreCompleto}?\n\nSe restablecerá su perfil, sus cuentas y su acceso de usuario con 0 intentos fallidos.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: darDeBaja ? AppColors.error : AppColors.success,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final prov = context.read<AdminProvider>();
              final msg = await prov.cambiarEstadoCliente(
                clienteId: cliente.id,
                accion: darDeBaja ? 'BAJA' : 'REACTIVAR',
              );
              if (!mounted) return;
              if (msg != null) {
                AppNotification.showSuccess(context, message: msg);
              } else {
                AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo cambiar el estado');
              }
            },
            child: Text(darDeBaja ? 'Confirmar Baja' : 'Confirmar Reactivación'),
          ),
        ],
      ),
    );
  }

  Future<void> _desbloquearUsuario(int usuarioId, String nombre) async {
    final prov = context.read<AdminProvider>();
    final msg = await prov.desbloquearUsuario(usuarioId);
    if (!mounted) return;
    if (msg != null) {
      AppNotification.showSuccess(context, message: '$msg ($nombre)');
    } else {
      AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo desbloquear el usuario');
    }
  }

  Future<void> _verDetalleUsuario(int usuarioId) async {
    final prov = context.read<AdminProvider>();
    final detalle = await prov.consultarUsuarioPorId(usuarioId);
    if (!mounted) return;
    if (detalle == null) {
      AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo consultar el usuario');
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.admin_panel_settings_outlined, color: AppColors.primary),
            const SizedBox(width: 8),
            Text('Usuario #${detalle.id}'),
          ],
        ),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _kvRow('Correo', detalle.correo),
              _kvRow('Rol', detalle.isAdmin ? 'Administrador' : 'Cliente'),
              _kvRow('Estatus Acceso', detalle.activo ? 'Activo' : 'Suspendido / Inactivo',
                  color: detalle.activo ? AppColors.success : AppColors.error),
              _kvRow('Intentos Fallidos', '${detalle.intentosFallidos} / 3',
                  color: detalle.intentosFallidos >= 3 ? AppColors.error : AppColors.textPrimary),
              if (detalle.fechaCreacion != null)
                _kvRow('Fecha Registro', CurrencyFormatter.formatDate(detalle.fechaCreacion!)),
            ],
          ),
        ),
        actions: [
          if (detalle.isBloqueado)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
              onPressed: () async {
                Navigator.of(ctx).pop();
                await _desbloquearUsuario(detalle.id, detalle.correo);
              },
              icon: const Icon(Icons.lock_open_rounded, size: 17),
              label: const Text('Desbloquear Usuario'),
            ),
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _abrirDepositoAdmin(Cuenta cuenta, String titular) {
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
                                const Text('Abonar Saldo (Admin)', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                                Text('$titular · ${cuenta.numeroCuenta}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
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
                          labelText: 'Monto a acreditar (MXN)',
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

  Future<void> _toggleCuentaAdmin(Cuenta cuenta, bool activo) async {
    final prov = context.read<AdminProvider>();
    final res = await prov.cambiarEstadoCuenta(numeroCuenta: cuenta.numeroCuenta, activo: activo);
    if (!mounted) return;
    if (res != null) {
      AppNotification.showSuccess(
        context,
        message: activo ? 'Cuenta ${cuenta.numeroCuenta} encendida' : 'Cuenta ${cuenta.numeroCuenta} apagada',
      );
    } else {
      AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo cambiar el estado');
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final pagina = adminProvider.paginaClientes;
    final clientes = adminProvider.clientes;

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Encabezado
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gestión de Clientes (Administración)',
                            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.3),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Consulta flexible y paginada: edita datos, da de baja/reactiva, desbloquea usuarios y abona saldo',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _mostrarFiltrosAvanzados = !_mostrarFiltrosAvanzados),
                      icon: Icon(_mostrarFiltrosAvanzados ? Icons.expand_less_rounded : Icons.tune_rounded, size: 18),
                      label: Text(_mostrarFiltrosAvanzados ? 'Ocultar filtros' : 'Filtros avanzados'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Barra principal de búsqueda
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 280,
                      child: TextField(
                        controller: _filtroCtrl,
                        onSubmitted: (_) => _buscar(pagina: 0),
                        decoration: const InputDecoration(
                          labelText: 'Búsqueda general (nombre, correo, etc.)',
                          prefixIcon: Icon(Icons.search_rounded, size: 20),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 190,
                      child: DropdownButtonFormField<bool?>(
                        initialValue: _soloActivos,
                        decoration: const InputDecoration(labelText: 'Estado Cliente'),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Todos')),
                          DropdownMenuItem(value: true, child: Text('Solo Activos')),
                          DropdownMenuItem(value: false, child: Text('Solo Inactivos')),
                        ],
                        onChanged: (v) {
                          setState(() => _soloActivos = v);
                          _buscar(pagina: 0);
                        },
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      child: DropdownButtonFormField<int>(
                        initialValue: _tamanoPagina,
                        decoration: const InputDecoration(labelText: 'Por página'),
                        items: const [
                          DropdownMenuItem(value: 5, child: Text('5')),
                          DropdownMenuItem(value: 10, child: Text('10')),
                          DropdownMenuItem(value: 20, child: Text('20')),
                          DropdownMenuItem(value: 50, child: Text('50')),
                        ],
                        onChanged: (v) {
                          setState(() => _tamanoPagina = v ?? 10);
                          _buscar(pagina: 0);
                        },
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: adminProvider.isLoadingClientes ? null : () => _buscar(pagina: 0),
                      icon: const Icon(Icons.search_rounded, size: 18),
                      label: const Text('Buscar'),
                    ),
                    OutlinedButton.icon(
                      onPressed: adminProvider.isLoadingClientes ? null : _limpiarFiltros,
                      icon: const Icon(Icons.clear_all_rounded, size: 18),
                      label: const Text('Limpiar'),
                    ),
                  ],
                ),

                // Filtros avanzados colapsables (CURP, RFC, Email, Cuenta, Rango de fechas)
                if (_mostrarFiltrosAvanzados) ...[
                  const Divider(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: 210,
                        child: TextField(
                          controller: _curpCtrl,
                          decoration: const InputDecoration(labelText: 'CURP'),
                        ),
                      ),
                      SizedBox(
                        width: 180,
                        child: TextField(
                          controller: _rfcCtrl,
                          decoration: const InputDecoration(labelText: 'RFC'),
                        ),
                      ),
                      SizedBox(
                        width: 220,
                        child: TextField(
                          controller: _emailCtrl,
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                      ),
                      SizedBox(
                        width: 180,
                        child: TextField(
                          controller: _cuentaCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(labelText: 'No. Cuenta'),
                        ),
                      ),
                      SizedBox(
                        width: 165,
                        child: TextField(
                          controller: _fechaInicioCtrl,
                          readOnly: true,
                          onTap: () => _pickFecha(_fechaInicioCtrl),
                          decoration: const InputDecoration(
                            labelText: 'Fecha Inicio',
                            suffixIcon: Icon(Icons.calendar_today_outlined, size: 16),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 165,
                        child: TextField(
                          controller: _fechaFinCtrl,
                          readOnly: true,
                          onTap: () => _pickFecha(_fechaFinCtrl),
                          decoration: const InputDecoration(
                            labelText: 'Fecha Fin',
                            suffixIcon: Icon(Icons.calendar_today_outlined, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Resultados paginados
          Expanded(
            child: adminProvider.isLoadingClientes
                ? const Center(child: CircularProgressIndicator())
                : clientes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline_rounded, size: 58, color: AppColors.textMuted.withValues(alpha: 0.5)),
                            const SizedBox(height: 10),
                            const Text('No se encontraron clientes con esos criterios', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: clientes.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) => _buildClienteCard(clientes[i]),
                      ),
          ),

          // Barra de paginación
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${pagina.totalElements} cliente(s) · Página ${pagina.totalPages == 0 ? 0 : pagina.number + 1} de ${pagina.totalPages}',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: (!pagina.first && !adminProvider.isLoadingClientes)
                          ? () => adminProvider.irAPagina(pagina.number - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded, size: 18),
                      label: const Text('Anterior'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: (!pagina.last && pagina.totalPages > 0 && !adminProvider.isLoadingClientes)
                          ? () => adminProvider.irAPagina(pagina.number + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded, size: 18),
                      label: const Text('Siguiente'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClienteCard(ClientePerfil c) {
    final usuarioBloqueado = c.usuarioBloqueado;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    c.nombre.isNotEmpty ? c.nombre[0].toUpperCase() : 'C',
                    style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 17),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '#${c.id} · ${c.nombreCompleto}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                          _statusPill(
                            c.activo ? 'Cliente Activo' : 'Dado de Baja',
                            c.activo ? AppColors.success : AppColors.error,
                            c.activo ? AppColors.successBackground : AppColors.errorBackground,
                          ),
                          if (c.usuarioId != null)
                            _statusPill(
                              usuarioBloqueado
                                  ? 'Usuario Bloqueado (${c.usuarioIntentosFallidos ?? 0}/3)'
                                  : 'Acceso Activo',
                              usuarioBloqueado ? AppColors.warning : AppColors.accentDark,
                              usuarioBloqueado ? AppColors.warningBackground : AppColors.successBackground,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${c.email}  ·  Tel: ${c.telefonoMovil ?? 'N/A'}  ·  CURP: ${c.curp ?? 'N/A'}  ·  RFC: ${c.rfc ?? 'N/A'}',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                // Acciones de cliente y usuario
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                      onPressed: () => _abrirEditarCliente(c),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Editar', style: TextStyle(fontSize: 12.5)),
                    ),
                    if (c.usuarioId != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                        onPressed: () => _verDetalleUsuario(c.usuarioId!),
                        icon: const Icon(Icons.person_search_outlined, size: 16),
                        label: const Text('Usuario', style: TextStyle(fontSize: 12.5)),
                      ),
                    if (c.usuarioId != null && usuarioBloqueado)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.warning,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onPressed: () => _desbloquearUsuario(c.usuarioId!, c.nombreCompleto),
                        icon: const Icon(Icons.lock_open_rounded, size: 16),
                        label: const Text('Desbloquear', style: TextStyle(fontSize: 12.5)),
                      ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.activo ? AppColors.error : AppColors.success,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      onPressed: () => _confirmarCambioEstadoCliente(c),
                      icon: Icon(c.activo ? Icons.block_rounded : Icons.check_circle_outline_rounded, size: 16),
                      label: Text(c.activo ? 'Dar de Baja' : 'Reactivar', style: const TextStyle(fontSize: 12.5)),
                    ),
                  ],
                ),
              ],
            ),

            // Cuentas asociadas del cliente
            if (c.cuentas.isNotEmpty) ...[
              const Divider(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: c.cuentas
                    .map((cuenta) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                cuenta.activo ? Icons.credit_card_rounded : Icons.credit_card_off_rounded,
                                size: 18,
                                color: cuenta.activo ? AppColors.primary : AppColors.error,
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cuenta ${cuenta.numeroCuenta}',
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, fontFamily: 'monospace', color: AppColors.primary),
                                  ),
                                  Text(
                                    'Saldo: ${CurrencyFormatter.formatMoney(cuenta.saldo)} MXN · ${cuenta.activo ? 'Activa' : 'Apagada'}',
                                    style: TextStyle(fontSize: 11.5, color: cuenta.activo ? AppColors.textSecondary : AppColors.error),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              TextButton.icon(
                                onPressed: cuenta.activo ? () => _abrirDepositoAdmin(cuenta, c.nombreCompleto) : null,
                                icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                                label: const Text('Abonar'),
                              ),
                              Switch(
                                value: cuenta.activo,
                                activeThumbColor: AppColors.success,
                                onChanged: (val) => _toggleCuentaAdmin(cuenta, val),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusPill(String label, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Widget _kvRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color ?? AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import 'editar_cliente_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PagoProvider>().cargarPerfilCompleto();
    });
  }

  void _copiar(String valor, String etiqueta) {
    Clipboard.setData(ClipboardData(text: valor));
    AppNotification.showSuccess(context, message: '$etiqueta copiado al portapapeles');
  }

  void _abrirEditarPerfil(ClientePerfil perfil) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditarClienteScreen(
          perfil: perfil,
          titulo: 'Actualizar Mi Información',
          onGuardar: (req) async {
            final prov = context.read<PagoProvider>();
            final ok = await prov.actualizarMiPerfil(req);
            if (!mounted) return false;
            if (ok) {
              AppNotification.showSuccess(context, message: 'Información actualizada correctamente');
            } else {
              AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo actualizar');
            }
            return ok;
          },
        ),
      ),
    );
  }

  void _abrirTransferencia(Cuenta cuentaOrigen) {
    final formKey = GlobalKey<FormState>();
    final destinoCtrl = TextEditingController();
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
                const Text('Transferir a Otra Cuenta', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary)),
                const SizedBox(height: 4),
                Text(
                  'Saldo disponible: ${CurrencyFormatter.formatMoney(cuentaOrigen.saldo)} MXN',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.accentDark, fontWeight: FontWeight.w600),
                ),
                const Divider(height: 22),
                TextFormField(
                  controller: destinoCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Cuenta Destino (10 dígitos)',
                    counterText: '',
                    prefixIcon: Icon(Icons.account_balance_outlined),
                  ),
                  validator: (v) {
                    final val = v?.trim() ?? '';
                    if (val.length != 10) return 'Ingresa una cuenta de 10 dígitos';
                    if (val == cuentaOrigen.numeroCuenta) return 'No puedes transferir a tu propia cuenta';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: montoCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Monto a transferir (MXN)',
                    prefixText: '\$ ',
                  ),
                  validator: (v) {
                    final n = double.tryParse(v?.trim() ?? '');
                    if (n == null || n <= 0) return 'Ingresa un monto mayor a \$0.00';
                    if (n > cuentaOrigen.saldo) return 'Saldo insuficiente';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final monto = double.parse(montoCtrl.text.trim());
                    final prov = context.read<PagoProvider>();
                    final msg = await prov.transferirAOtraCuenta(
                      numeroCuentaDestino: destinoCtrl.text.trim(),
                      monto: monto,
                    );
                    if (!ctx.mounted || !mounted) return;
                    if (msg != null) {
                      Navigator.of(ctx).pop();
                      AppNotification.showSuccess(context, message: msg);
                    } else {
                      AppNotification.showError(context, message: prov.errorMessage ?? 'Error al transferir');
                    }
                  },
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Enviar Transferencia'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleEstadoCuenta(Cuenta cuenta, bool activo) async {
    final prov = context.read<PagoProvider>();
    final res = await prov.cambiarEstadoMiCuenta(numeroCuenta: cuenta.numeroCuenta, activo: activo);
    if (!mounted) return;
    if (res != null) {
      AppNotification.showSuccess(
        context,
        message: activo
            ? 'Tarjeta/cuenta encendida correctamente'
            : 'Tarjeta/cuenta apagada. No se permitirán pagos hasta que la enciendas.',
      );
    } else {
      AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo cambiar el estado');
    }
  }

  void _abrirDialogoNip({required bool esCreacion}) {
    final formKey = GlobalKey<FormState>();
    final nipActualCtrl = TextEditingController();
    final nipNuevoCtrl = TextEditingController();
    final confirmarCtrl = TextEditingController();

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
                Text(
                  esCreacion ? 'Crear NIP de Seguridad (4 dígitos)' : 'Modificar NIP de Seguridad',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
                const Divider(height: 22),
                if (!esCreacion) ...[
                  TextFormField(
                    controller: nipActualCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    obscureText: true,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'NIP Actual', counterText: ''),
                    validator: (v) => v == null || v.trim().length < 4 ? 'Ingresa tu NIP actual' : null,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: nipNuevoCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Nuevo NIP (4 dígitos)', counterText: ''),
                  validator: (v) => v == null || v.trim().length != 4 ? 'Exactamente 4 dígitos' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmarCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Confirmar NIP (4 dígitos)', counterText: ''),
                  validator: (v) => v?.trim() != nipNuevoCtrl.text.trim() ? 'Los NIP no coinciden' : null,
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final prov = context.read<PagoProvider>();
                    final ok = esCreacion
                        ? await prov.configurarNip(nipNuevo: nipNuevoCtrl.text.trim(), confirmarNip: confirmarCtrl.text.trim())
                        : await prov.actualizarNip(
                            nipActual: nipActualCtrl.text.trim(),
                            nipNuevo: nipNuevoCtrl.text.trim(),
                            confirmarNip: confirmarCtrl.text.trim(),
                          );
                    if (!ctx.mounted || !mounted) return;
                    if (ok) {
                      Navigator.of(ctx).pop();
                      AppNotification.showSuccess(
                        context,
                        message: esCreacion ? 'NIP creado correctamente' : 'NIP actualizado correctamente',
                      );
                    } else {
                      AppNotification.showError(context, message: prov.errorMessage ?? 'Error al guardar NIP');
                    }
                  },
                  child: Text(esCreacion ? 'Guardar NIP' : 'Actualizar NIP'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _abrirDialogoPassword(int usuarioId) {
    final formKey = GlobalKey<FormState>();
    final actualCtrl = TextEditingController();
    final nuevaCtrl = TextEditingController();
    final confirmarCtrl = TextEditingController();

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
                const Text('Cambiar Contraseña', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary)),
                const Divider(height: 22),
                TextFormField(
                  controller: actualCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Contraseña Actual'),
                  validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nuevaCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Nueva Contraseña'),
                  validator: (v) {
                    if (v == null || v.length < 8) return 'Mínimo 8 caracteres';
                    if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&._\-#])').hasMatch(v)) {
                      return 'Incluye mayúscula, minúscula, número y símbolo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmarCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Confirmar Nueva Contraseña'),
                  validator: (v) => v != nuevaCtrl.text ? 'Las contraseñas no coinciden' : null,
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final prov = context.read<PagoProvider>();
                    final ok = await prov.actualizarPassword(
                      usuarioId: usuarioId,
                      passwordActual: actualCtrl.text,
                      passwordNuevo: nuevaCtrl.text,
                    );
                    if (!ctx.mounted || !mounted) return;
                    if (ok) {
                      Navigator.of(ctx).pop();
                      AppNotification.showSuccess(context, message: 'Contraseña actualizada correctamente');
                    } else {
                      AppNotification.showError(context, message: prov.errorMessage ?? 'Error al cambiar contraseña');
                    }
                  },
                  child: const Text('Guardar Contraseña'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final pagoProvider = context.watch<PagoProvider>();
    final session = authProvider.userSession;
    final perfil = pagoProvider.clientePerfil;
    final cuentas = pagoProvider.cuentas;
    final estadoNip = pagoProvider.estadoNip;
    final bool tieneNip = estadoNip?.nipConfigurado ?? false;
    final bool nipBloqueado = estadoNip?.bloqueado ?? false;

    final String displayName = perfil?.nombreCompleto.isNotEmpty == true
        ? perfil!.nombreCompleto
        : (session?.correo ?? 'Usuario');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mi Cuenta'),
        automaticallyImplyLeading: false,
        actions: [
          if (perfil != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Editar información',
              onPressed: () => _abrirEditarPerfil(perfil),
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => pagoProvider.cargarPerfilCompleto(),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => pagoProvider.cargarPerfilCompleto(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: const Border(bottom: BorderSide(color: AppColors.accent, width: 3)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.accent, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.accent),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(displayName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(perfil?.email ?? session?.correo ?? '', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: Color(0xFFD6E0DA))),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          session?.isAdmin == true ? 'Administrador' : 'Cliente GestoPago',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.accent, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Mis Cuentas Bancarias (Switch Encender/Apagar + Transferir)
                if (cuentas.isNotEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.account_balance_wallet_outlined, size: 18, color: AppColors.primary),
                              SizedBox(width: 8),
                              Text('Mis Cuentas y Tarjeta', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
                            ],
                          ),
                          const Divider(height: 20),
                          ...cuentas.map((c) => Container(
                                margin: const EdgeInsets.only(bottom: 10),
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
                                        SelectableText(
                                          c.numeroCuenta,
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, fontFamily: 'monospace', color: AppColors.primary),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.copy_rounded, size: 17, color: AppColors.accentDark),
                                          onPressed: () => _copiar(c.numeroCuenta, 'Número de cuenta'),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Saldo Disponible', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                                        Text(
                                          '${CurrencyFormatter.formatMoney(c.saldo)} MXN',
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 18),
                                    Row(
                                      children: [
                                        Icon(
                                          c.activo ? Icons.credit_score_rounded : Icons.credit_card_off_rounded,
                                          size: 18,
                                          color: c.activo ? AppColors.success : AppColors.error,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            c.activo ? 'Tarjeta Encendida' : 'Tarjeta Apagada',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: c.activo ? AppColors.textPrimary : AppColors.error,
                                            ),
                                          ),
                                        ),
                                        Switch(
                                          value: c.activo,
                                          activeThumbColor: AppColors.success,
                                          onChanged: (val) => _toggleEstadoCuenta(c, val),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ElevatedButton.icon(
                                      onPressed: c.activo ? () => _abrirTransferencia(c) : null,
                                      icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                                      label: const Text('Transferir a Otra Cuenta'),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Seguridad y NIP
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.security_rounded, size: 18, color: AppColors.primary),
                            SizedBox(width: 8),
                            Text('Seguridad y NIP Transaccional', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
                          ],
                        ),
                        const Divider(height: 20),
                        _buildRow(
                          'NIP de Seguridad',
                          nipBloqueado ? 'Bloqueado' : (tieneNip ? 'Configurado' : 'Sin configurar'),
                          valueColor: nipBloqueado ? AppColors.error : (tieneNip ? AppColors.success : AppColors.warning),
                        ),
                        _buildRow('Verificación 2FA', 'Habilitada', valueColor: AppColors.success),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: nipBloqueado ? null : () => _abrirDialogoNip(esCreacion: !tieneNip),
                          icon: Icon(tieneNip ? Icons.edit_outlined : Icons.add_moderator_outlined, size: 18),
                          label: Text(tieneNip ? 'Modificar NIP (4 dígitos)' : 'Crear NIP de Seguridad'),
                        ),
                        if (session != null) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () => _abrirDialogoPassword(session.usuarioId),
                            icon: const Icon(Icons.lock_reset_rounded, size: 18),
                            label: const Text('Cambiar Contraseña'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                if (perfil != null) ...[
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.badge_outlined, size: 18, color: AppColors.primary),
                                  SizedBox(width: 8),
                                  Text('Mi Expediente', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
                                ],
                              ),
                              TextButton.icon(
                                onPressed: () => _abrirEditarPerfil(perfil),
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                label: const Text('Editar'),
                              ),
                            ],
                          ),
                          const Divider(height: 18),
                          _buildRow('CURP', perfil.curp ?? 'N/A', monospace: true),
                          _buildRow('RFC', perfil.rfc ?? 'N/A', monospace: true),
                          _buildRow('Teléfono', perfil.telefonoMovil ?? 'N/A', monospace: true),
                          _buildRow('Estado Civil', perfil.estadoCivil ?? 'N/A'),
                          _buildRow('Ocupación', perfil.ocupacion ?? 'N/A'),
                          _buildRow('Empresa', perfil.empresa ?? 'N/A'),
                          const Divider(height: 16),
                          Text(
                            perfil.domicilio?.direccionFormateada ?? 'Sin domicilio registrado',
                            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 22),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error, width: 1.3),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Cerrar Sesión Segura'),
                  onPressed: () async {
                    await authProvider.logout();
                    if (context.mounted) {
                      context.read<PagoProvider>().limpiarEstado();
                      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {Color? valueColor, bool monospace = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: valueColor ?? AppColors.textPrimary,
                fontFamily: monospace ? 'monospace' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

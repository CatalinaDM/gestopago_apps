import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import 'web_editar_cliente_dialog.dart';

class WebPerfilView extends StatefulWidget {
  const WebPerfilView({super.key});

  @override
  State<WebPerfilView> createState() => _WebPerfilViewState();
}

class _WebPerfilViewState extends State<WebPerfilView> {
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
    showDialog(
      context: context,
      builder: (_) => WebEditarClienteDialog(
        perfil: perfil,
        titulo: 'Actualizar Mi Información',
        onGuardar: (req) async {
          final prov = context.read<PagoProvider>();
          final ok = await prov.actualizarMiPerfil(req);
          if (!mounted) return false;
          if (ok) {
            AppNotification.showSuccess(context, message: 'Información actualizada correctamente');
          } else {
            AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo actualizar la información');
          }
          return ok;
        },
      ),
    );
  }

  void _abrirDialogoTransferencia(Cuenta cuentaOrigen) {
    final formKey = GlobalKey<FormState>();
    final cuentaDestinoCtrl = TextEditingController();
    final montoCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final pagoProvider = ctx.watch<PagoProvider>();
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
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
                            child: const Icon(Icons.swap_horiz_rounded, color: AppColors.accent, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Transferir a Otra Cuenta', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.primary)),
                                Text(
                                  'Disponible: ${CurrencyFormatter.formatMoney(cuentaOrigen.saldo)} MXN',
                                  style: const TextStyle(fontSize: 12, color: AppColors.accentDark, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(ctx).pop()),
                        ],
                      ),
                      const Divider(height: 24),
                      TextFormField(
                        controller: cuentaDestinoCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'Número de Cuenta Destino (10 dígitos)',
                          hintText: 'Ej. 1234567890',
                          counterText: '',
                          prefixIcon: Icon(Icons.account_balance_outlined),
                        ),
                        validator: (v) {
                          final val = v?.trim() ?? '';
                          if (val.length != 10) return 'Ingresa una cuenta destino de 10 dígitos';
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: pagoProvider.isSavingNip ? null : () => Navigator.of(ctx).pop(),
                            child: const Text('Cancelar'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: pagoProvider.isSavingNip
                                ? null
                                : () async {
                                    if (!formKey.currentState!.validate()) return;
                                    final monto = double.parse(montoCtrl.text.trim());
                                    final prov = context.read<PagoProvider>();
                                    final msg = await prov.transferirAOtraCuenta(
                                      numeroCuentaDestino: cuentaDestinoCtrl.text.trim(),
                                      monto: monto,
                                    );
                                    if (!ctx.mounted || !mounted) return;
                                    if (msg != null) {
                                      Navigator.of(ctx).pop();
                                      AppNotification.showSuccess(context, message: msg);
                                    } else {
                                      AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo realizar la transferencia');
                                    }
                                  },
                            icon: const Icon(Icons.send_rounded, size: 17),
                            label: const Text('Enviar Transferencia'),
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

  Future<void> _toggleEstadoCuenta(Cuenta cuenta, bool nuevoEstado) async {
    final prov = context.read<PagoProvider>();
    final res = await prov.cambiarEstadoMiCuenta(
      numeroCuenta: cuenta.numeroCuenta,
      activo: nuevoEstado,
    );
    if (!mounted) return;
    if (res != null) {
      AppNotification.showSuccess(
        context,
        message: nuevoEstado
            ? 'Tarjeta/cuenta encendida correctamente'
            : 'Tarjeta/cuenta apagada. No se permitirán pagos hasta que la enciendas.',
      );
    } else {
      AppNotification.showError(context, message: prov.errorMessage ?? 'No se pudo cambiar el estado de la cuenta');
    }
  }

  void _abrirDialogoNip({required bool esCreacion}) {
    final formKey = GlobalKey<FormState>();
    final nipActualCtrl = TextEditingController();
    final nipNuevoCtrl = TextEditingController();
    final confirmarCtrl = TextEditingController();
    bool obscureActual = true;
    bool obscureNuevo = true;
    bool obscureConfirm = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final pagoProvider = ctx.watch<PagoProvider>();
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.all(26),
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
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.pin_outlined, color: AppColors.accent, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  esCreacion ? 'Crear NIP de Seguridad' : 'Modificar NIP de Seguridad',
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.primary),
                                ),
                                Text(
                                  esCreacion
                                      ? 'Elige tu NIP personal de 4 dígitos para autorizar pagos'
                                      : 'Ingresa tu NIP actual y define uno nuevo de 4 dígitos',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const Divider(height: 24, color: AppColors.border),

                      if (!esCreacion) ...[
                        const Text('NIP Actual:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: nipActualCtrl,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          obscureText: obscureActual,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 6),
                          decoration: InputDecoration(
                            hintText: '••••',
                            counterText: '',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(obscureActual ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                              onPressed: () => setModalState(() => obscureActual = !obscureActual),
                            ),
                          ),
                          validator: (v) => v == null || v.trim().length < 4 ? 'Ingresa tu NIP actual' : null,
                        ),
                        const SizedBox(height: 14),
                      ],

                      Text(
                        esCreacion ? 'NIP de Seguridad (4 dígitos):' : 'Nuevo NIP (4 dígitos):',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: nipNuevoCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        obscureText: obscureNuevo,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 8),
                        decoration: InputDecoration(
                          hintText: '••••',
                          counterText: '',
                          prefixIcon: const Icon(Icons.vpn_key_outlined),
                          suffixIcon: IconButton(
                            icon: Icon(obscureNuevo ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                            onPressed: () => setModalState(() => obscureNuevo = !obscureNuevo),
                          ),
                        ),
                        validator: (v) => v == null || v.trim().length != 4 ? 'Debe ser de 4 dígitos numéricos' : null,
                      ),
                      const SizedBox(height: 14),

                      const Text('Confirmar NIP (4 dígitos):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: confirmarCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        obscureText: obscureConfirm,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 8),
                        decoration: InputDecoration(
                          hintText: '••••',
                          counterText: '',
                          prefixIcon: const Icon(Icons.verified_user_outlined),
                          suffixIcon: IconButton(
                            icon: Icon(obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                            onPressed: () => setModalState(() => obscureConfirm = !obscureConfirm),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length != 4) return 'Confirma el NIP de 4 dígitos';
                          if (v.trim() != nipNuevoCtrl.text.trim()) return 'Los NIP ingresados no coinciden';
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: pagoProvider.isSavingNip ? null : () => Navigator.of(ctx).pop(),
                            child: const Text('Cancelar'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: pagoProvider.isSavingNip
                                ? null
                                : () async {
                                    if (!formKey.currentState!.validate()) return;
                                    final prov = context.read<PagoProvider>();
                                    final ok = esCreacion
                                        ? await prov.configurarNip(
                                            nipNuevo: nipNuevoCtrl.text.trim(),
                                            confirmarNip: confirmarCtrl.text.trim(),
                                          )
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
                                        message: esCreacion
                                            ? 'NIP de seguridad creado correctamente'
                                            : 'NIP de seguridad actualizado correctamente',
                                      );
                                    } else {
                                      AppNotification.showError(
                                        context,
                                        message: prov.errorMessage ?? 'No se pudo guardar el NIP',
                                      );
                                    }
                                  },
                            child: pagoProvider.isSavingNip
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Text(esCreacion ? 'Guardar NIP' : 'Actualizar NIP'),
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

  void _abrirDialogoPassword(int usuarioId) {
    final formKey = GlobalKey<FormState>();
    final actualCtrl = TextEditingController();
    final nuevaCtrl = TextEditingController();
    final confirmarCtrl = TextEditingController();
    bool obscureActual = true;
    bool obscureNueva = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final pagoProvider = ctx.watch<PagoProvider>();
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.all(26),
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
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.lock_reset_rounded, color: AppColors.accent, size: 22),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cambiar Contraseña',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.primary),
                                ),
                                Text(
                                  'Mínimo 8 caracteres, mayúscula, minúscula, número y símbolo',
                                  style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const Divider(height: 24, color: AppColors.border),

                      const Text('Contraseña Actual:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: actualCtrl,
                        obscureText: obscureActual,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(obscureActual ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                            onPressed: () => setModalState(() => obscureActual = !obscureActual),
                          ),
                        ),
                        validator: (v) => v == null || v.isEmpty ? 'Ingresa tu contraseña actual' : null,
                      ),
                      const SizedBox(height: 14),

                      const Text('Nueva Contraseña:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: nuevaCtrl,
                        obscureText: obscureNueva,
                        decoration: InputDecoration(
                          hintText: 'Nueva contraseña segura',
                          prefixIcon: const Icon(Icons.key_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(obscureNueva ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                            onPressed: () => setModalState(() => obscureNueva = !obscureNueva),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.length < 8) return 'Mínimo 8 caracteres';
                          if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&._\-#])').hasMatch(v)) {
                            return 'Incluye mayúscula, minúscula, número y símbolo';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      const Text('Confirmar Nueva Contraseña:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: confirmarCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Repite la nueva contraseña',
                          prefixIcon: Icon(Icons.verified_user_outlined),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Confirma tu nueva contraseña';
                          if (v != nuevaCtrl.text) return 'Las contraseñas no coinciden';
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: pagoProvider.isSavingNip ? null : () => Navigator.of(ctx).pop(),
                            child: const Text('Cancelar'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: pagoProvider.isSavingNip
                                ? null
                                : () async {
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
                                      AppNotification.showSuccess(
                                        context,
                                        message: 'Contraseña actualizada correctamente',
                                      );
                                    } else {
                                      AppNotification.showError(
                                        context,
                                        message: prov.errorMessage ?? 'No se pudo cambiar la contraseña',
                                      );
                                    }
                                  },
                            child: pagoProvider.isSavingNip
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Text('Guardar Contraseña'),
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

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final pagoProvider = context.watch<PagoProvider>();
    final session = authProvider.userSession;
    final perfil = pagoProvider.clientePerfil;
    final cuentas = pagoProvider.cuentas;
    final estadoNip = pagoProvider.estadoNip;

    final String displayName = perfil?.nombreCompleto.isNotEmpty == true
        ? perfil!.nombreCompleto
        : (session?.correo ?? 'Usuario');
    final String initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner de encabezado de perfil
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: const Border(
                bottom: BorderSide(color: AppColors.accent, width: 3),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.accent),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        perfil?.email ?? session?.correo ?? '',
                        style: const TextStyle(color: Color(0xFFD6E0DA), fontSize: 13.5),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _buildHeaderPill(
                            session?.isAdmin == true ? 'Administrador' : 'Cliente GestoPago',
                            AppColors.accent,
                          ),
                          _buildHeaderPill(
                            (perfil?.activo ?? true) ? 'Cuenta Activa' : 'Inactiva',
                            (perfil?.activo ?? true) ? AppColors.success : AppColors.error,
                          ),
                          if (perfil?.fechaCreacion != null)
                            _buildHeaderPill(
                              'Miembro desde ${CurrencyFormatter.formatDate(perfil!.fechaCreacion!).split(' ').first}',
                              const Color(0xFFD6E0DA),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (perfil != null) ...[
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.primary,
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Editar Datos'),
                        onPressed: () => _abrirEditarPerfil(perfil),
                      ),
                      const SizedBox(width: 10),
                    ],
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Actualizar'),
                      onPressed: pagoProvider.isLoadingPerfil ? null : () => pagoProvider.cargarPerfilCompleto(),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (pagoProvider.isLoadingPerfil && perfil == null) ...[
            const SizedBox(height: 48),
            const Center(child: CircularProgressIndicator()),
          ] else ...[
            const SizedBox(height: 22),

            // Fila 1: Cuentas Bancarias + Seguridad y NIP
            LayoutBuilder(
              builder: (ctx, constraints) {
                final bool twoCols = constraints.maxWidth >= 820;
                final cuentasCard = _buildCuentasCard(cuentas);
                final seguridadCard = _buildSeguridadCard(estadoNip, session);

                if (twoCols) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: cuentasCard),
                      const SizedBox(width: 20),
                      Expanded(child: seguridadCard),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    cuentasCard,
                    const SizedBox(height: 16),
                    seguridadCard,
                  ],
                );
              },
            ),

            if (perfil != null) ...[
              const SizedBox(height: 20),

              // Fila 2: Datos Personales + Contacto y Domicilio
              LayoutBuilder(
                builder: (ctx, constraints) {
                  final bool twoCols = constraints.maxWidth >= 820;
                  final personalesCard = _buildDatosPersonalesCard(perfil);
                  final contactoCard = _buildContactoYDomicilioCard(perfil);

                  if (twoCols) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: personalesCard),
                        const SizedBox(width: 20),
                        Expanded(child: contactoCard),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      personalesCard,
                      const SizedBox(height: 16),
                      contactoCard,
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),
              _buildInfoLaboralCard(perfil),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildCuentasCard(List<Cuenta> cuentas) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.account_balance_wallet_outlined, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Mis Cuentas Bancarias',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ],
            ),
            const Divider(height: 24, color: AppColors.border),
            if (cuentas.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No hay cuentas bancarias asociadas a este usuario.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
              )
            else
              ...cuentas.map((c) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'NÚMERO DE CUENTA',
                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.6),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: c.activo ? AppColors.successBackground : AppColors.errorBackground,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                c.activo ? 'Activa' : 'Inactiva',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: c.activo ? AppColors.success : AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: SelectableText(
                                c.numeroCuenta,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                  fontFamily: 'monospace',
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _copiar(c.numeroCuenta, 'Número de cuenta'),
                              icon: const Icon(Icons.copy_rounded, size: 15, color: AppColors.accentDark),
                              label: const Text('Copiar', style: TextStyle(fontSize: 12, color: AppColors.accentDark)),
                            ),
                          ],
                        ),
                        const Divider(height: 18, color: AppColors.border),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Saldo Disponible', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                            Text(
                              '${CurrencyFormatter.formatMoney(c.saldo)} MXN',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary),
                            ),
                          ],
                        ),
                        const Divider(height: 18, color: AppColors.border),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(
                                    c.activo ? Icons.credit_score_rounded : Icons.credit_card_off_rounded,
                                    size: 18,
                                    color: c.activo ? AppColors.success : AppColors.error,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      c.activo ? 'Tarjeta / Cuenta Encendida' : 'Tarjeta / Cuenta Apagada',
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
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              ),
                              onPressed: c.activo ? () => _abrirDialogoTransferencia(c) : null,
                              icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                              label: const Text('Transferir', style: TextStyle(fontSize: 12.5)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _buildSeguridadCard(EstadoNip? estadoNip, UserSession? session) {
    final bool tieneNip = estadoNip?.nipConfigurado ?? false;
    final bool bloqueado = estadoNip?.bloqueado ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.security_rounded, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Seguridad y NIP Transaccional',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ],
            ),
            const Divider(height: 24, color: AppColors.border),

            // Bloque NIP
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'NIP de Seguridad (Pagos)',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: bloqueado
                              ? AppColors.errorBackground
                              : (tieneNip ? AppColors.successBackground : AppColors.warningBackground),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          bloqueado ? 'Bloqueado' : (tieneNip ? 'Configurado' : 'Sin configurar'),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: bloqueado
                                ? AppColors.error
                                : (tieneNip ? AppColors.success : AppColors.warning),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tieneNip
                        ? (estadoNip?.fechaActualizacionNip != null
                            ? 'Última actualización: ${CurrencyFormatter.formatDate(estadoNip!.fechaActualizacionNip!)}'
                            : 'Tu NIP personal de 4 dígitos está activo para autorizar pagos.')
                        : 'Aún no has creado tu NIP de seguridad. Defínelo aquí o al realizar tu primer pago.',
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.35),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: bloqueado ? null : () => _abrirDialogoNip(esCreacion: !tieneNip),
                    icon: Icon(tieneNip ? Icons.edit_outlined : Icons.add_moderator_outlined, size: 18),
                    label: Text(tieneNip ? 'Modificar NIP' : 'Crear NIP de Seguridad'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            _buildInfoRow('Autenticación 2FA', 'Activa (Correo electrónico)', valueColor: AppColors.success),
            _buildInfoRow('Plataforma Activa', session?.plataforma ?? 'WEB'),
            const SizedBox(height: 12),

            if (session != null)
              OutlinedButton.icon(
                onPressed: () => _abrirDialogoPassword(session.usuarioId),
                icon: const Icon(Icons.lock_reset_rounded, size: 18),
                label: const Text('Cambiar Contraseña de Acceso'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatosPersonalesCard(ClientePerfil perfil) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.badge_outlined, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Datos Personales',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ],
            ),
            const Divider(height: 24, color: AppColors.border),
            _buildInfoRow('Nombre Completo', perfil.nombreCompleto),
            _buildInfoRow('Fecha de Nacimiento', perfil.fechaNacimiento ?? 'No registrada'),
            _buildInfoRow(
              'CURP',
              perfil.curp ?? 'No registrada',
              monospace: true,
              onCopy: perfil.curp != null ? () => _copiar(perfil.curp!, 'CURP') : null,
            ),
            _buildInfoRow(
              'RFC',
              perfil.rfc ?? 'No registrado',
              monospace: true,
              onCopy: perfil.rfc != null ? () => _copiar(perfil.rfc!, 'RFC') : null,
            ),
            _buildInfoRow('Sexo', perfil.sexoDescriptivo),
            _buildInfoRow('Nacionalidad', perfil.nacionalidad ?? 'No registrada'),
            _buildInfoRow('Estado Civil', perfil.estadoCivil ?? 'No registrado'),
          ],
        ),
      ),
    );
  }

  Widget _buildContactoYDomicilioCard(ClientePerfil perfil) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.contact_mail_outlined, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Contacto y Domicilio',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ],
            ),
            const Divider(height: 24, color: AppColors.border),
            _buildInfoRow('Correo Electrónico', perfil.email),
            _buildInfoRow('Teléfono Móvil', perfil.telefonoMovil ?? 'No registrado', monospace: true),
            if (perfil.telefonoAlternativo != null && perfil.telefonoAlternativo!.isNotEmpty)
              _buildInfoRow('Teléfono Alternativo', perfil.telefonoAlternativo!, monospace: true),
            const Divider(height: 20, color: AppColors.border),
            const Text(
              'Domicilio Registrado',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            Text(
              perfil.domicilio?.direccionFormateada ?? 'No registrado',
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoLaboralCard(ClientePerfil perfil) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.work_outline_rounded, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Información Laboral y Financiera',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ],
            ),
            const Divider(height: 24, color: AppColors.border),
            _buildInfoRow('Ocupación', perfil.ocupacion ?? 'No registrada'),
            _buildInfoRow('Empresa / Lugar de Trabajo', perfil.empresa ?? 'No registrada'),
            _buildInfoRow(
              'Ingreso Mensual Declarado',
              perfil.ingresoMensual != null ? '${CurrencyFormatter.formatMoney(perfil.ingresoMensual)} MXN' : 'No registrado',
              valueColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    Color? valueColor,
    bool monospace = false,
    VoidCallback? onCopy,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? AppColors.textPrimary,
                      fontFamily: monospace ? 'monospace' : null,
                    ),
                  ),
                ),
                if (onCopy != null) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: onCopy,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.copy_rounded, size: 14, color: AppColors.accentDark),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

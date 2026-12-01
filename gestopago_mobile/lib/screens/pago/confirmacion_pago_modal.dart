import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';

class ConfirmacionPagoModal extends StatefulWidget {
  final Producto producto;
  final Servicio servicio;
  final String numeroCuenta;
  final String? telefono;
  final String? referencia;
  final double monto;
  final Function(String nip) onConfirmar;

  const ConfirmacionPagoModal({
    super.key,
    required this.producto,
    required this.servicio,
    required this.numeroCuenta,
    this.telefono,
    this.referencia,
    required this.monto,
    required this.onConfirmar,
  });

  @override
  State<ConfirmacionPagoModal> createState() => _ConfirmacionPagoModalState();
}

class _ConfirmacionPagoModalState extends State<ConfirmacionPagoModal> {
  final TextEditingController _nipController = TextEditingController();
  final TextEditingController _confirmarNipController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _obscureNip = true;
  bool _obscureConfirmarNip = true;
  bool _estadoNipCargado = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<PagoProvider>().cargarEstadoNip();
      if (mounted) {
        setState(() => _estadoNipCargado = true);
      }
    });
  }

  @override
  void dispose() {
    _nipController.dispose();
    _confirmarNipController.dispose();
    super.dispose();
  }

  Future<void> _onConfirmarPressed() async {
    if (!_formKey.currentState!.validate()) return;

    final pagoProvider = context.read<PagoProvider>();
    final String nipIngresado = _nipController.text.trim();

    if (!pagoProvider.tieneNipConfigurado) {
      final creado = await pagoProvider.configurarNip(
        nipNuevo: nipIngresado,
        confirmarNip: _confirmarNipController.text.trim(),
      );
      if (!mounted) return;
      if (!creado) {
        AppNotification.showError(
          context,
          message: pagoProvider.errorMessage ?? 'No se pudo crear el NIP de seguridad',
        );
        return;
      }
      AppNotification.showSuccess(
        context,
        message: 'NIP de seguridad creado. Procesando tu pago...',
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    widget.onConfirmar(nipIngresado);
  }

  @override
  Widget build(BuildContext context) {
    final pagoProvider = context.watch<PagoProvider>();
    final bool cargandoEstado = !_estadoNipCargado || pagoProvider.isLoadingNip;
    final bool necesitaCrearNip = !cargandoEstado && !pagoProvider.tieneNipConfigurado;
    final bool estaOcupado = pagoProvider.isSavingNip || cargandoEstado;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.shield_outlined, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    necesitaCrearNip ? 'Crear NIP y Confirmar Pago' : 'Confirmar Operación',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Resumen de operación
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildRow('Servicio:', widget.servicio.servicio),
                    _buildRow('Producto:', widget.producto.producto),
                    if (widget.telefono != null && widget.telefono!.isNotEmpty)
                      _buildRow('Teléfono:', widget.telefono!),
                    if (widget.referencia != null && widget.referencia!.isNotEmpty)
                      _buildRow('Referencia:', widget.referencia!),
                    _buildRow('Cuenta Origen:', widget.numeroCuenta),
                    const Divider(height: 16, color: AppColors.border),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total a Descontar:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(
                          CurrencyFormatter.formatMoney(widget.monto),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (cargandoEstado)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 10),
                      Text('Verificando estado de NIP...', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    ],
                  ),
                )
              else if (necesitaCrearNip) ...[
                Container(
                  padding: const EdgeInsets.all(13),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDFA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF99F6E4)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.shield_outlined, color: AppColors.accentDark, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Crea tu NIP de Seguridad',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Aún no tienes un NIP configurado. Elige un código personal de 4 dígitos para autorizar tus pagos.',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'Nuevo NIP de Seguridad (4 dígitos):',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nipController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: _obscureNip,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8, color: AppColors.primary),
                  decoration: InputDecoration(
                    hintText: '••••',
                    counterText: '',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureNip ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscureNip = !_obscureNip),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().length != 4) {
                      return 'Crea un NIP de 4 dígitos numéricos';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                const Text(
                  'Confirmar NIP de Seguridad:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _confirmarNipController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: _obscureConfirmarNip,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8, color: AppColors.primary),
                  decoration: InputDecoration(
                    hintText: '••••',
                    counterText: '',
                    prefixIcon: const Icon(Icons.verified_user_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureConfirmarNip ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscureConfirmarNip = !_obscureConfirmarNip),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().length != 4) {
                      return 'Confirma tu NIP de 4 dígitos';
                    }
                    if (val.trim() != _nipController.text.trim()) {
                      return 'Los NIP ingresados no coinciden';
                    }
                    return null;
                  },
                ),
              ] else ...[
                if (pagoProvider.nipBloqueado)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.errorBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.lock_clock_outlined, color: AppColors.error, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tu NIP está bloqueado temporalmente por intentos fallidos.',
                            style: TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
                          ),
                        ),
                      ],
                    ),
                  ),
                const Text(
                  'NIP de Seguridad (4 dígitos):',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nipController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: _obscureNip,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8, color: AppColors.primary),
                  decoration: InputDecoration(
                    hintText: '••••',
                    counterText: '',
                    prefixIcon: const Icon(Icons.pin_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureNip ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscureNip = !_obscureNip),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().length != 4) {
                      return 'Ingresa los 4 dígitos de tu NIP';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 6),
                const Text(
                  'Puedes modificar tu NIP en cualquier momento desde Mi Perfil.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                ),
              ],
              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: estaOcupado ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      onPressed: (estaOcupado || pagoProvider.nipBloqueado) ? null : _onConfirmarPressed,
                      child: pagoProvider.isSavingNip
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(necesitaCrearNip ? 'Crear NIP y Pagar' : 'Confirmar y Pagar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import '../../widgets/web_service_logo_image.dart';
import 'web_comprobante_dialog.dart';

class WebFormularioPagoDialog extends StatefulWidget {
  final Producto producto;
  final Servicio servicio;

  const WebFormularioPagoDialog({
    super.key,
    required this.producto,
    required this.servicio,
  });

  @override
  State<WebFormularioPagoDialog> createState() => _WebFormularioPagoDialogState();
}

class _WebFormularioPagoDialogState extends State<WebFormularioPagoDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _referenciaController = TextEditingController();
  final TextEditingController _montoController = TextEditingController();
  final TextEditingController _nipController = TextEditingController();
  final TextEditingController _confirmarNipController = TextEditingController();

  bool _obscureNip = true;
  bool _obscureConfirmarNip = true;
  bool _estadoNipCargado = false;

  @override
  void initState() {
    super.initState();
    if (widget.producto.montoFijo && widget.producto.precio != null) {
      _montoController.text = widget.producto.precio!.toStringAsFixed(2);
    }
    if (widget.producto.modoCaptura == 'RECARGA') {
      _telefonoController.text = '5555555551';
    } else if (widget.producto.modoCaptura == 'PAGO_REFERENCIA') {
      _referenciaController.text = '25720381';
      if (_montoController.text.isEmpty) _montoController.text = '601.99';
    } else if (widget.producto.modoCaptura == 'PREPAGO_PIN') {
      _telefonoController.text = '5555555551';
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<PagoProvider>().cargarEstadoNip();
      if (mounted) {
        setState(() => _estadoNipCargado = true);
      }
    });
  }

  @override
  void dispose() {
    _telefonoController.dispose();
    _referenciaController.dispose();
    _montoController.dispose();
    _nipController.dispose();
    _confirmarNipController.dispose();
    super.dispose();
  }

  void _onPagar() async {
    if (!_formKey.currentState!.validate()) return;

    final pagoProvider = context.read<PagoProvider>();
    final cuenta = pagoProvider.selectedCuenta;

    if (cuenta == null) {
      AppNotification.showWarning(context, message: 'No tienes una cuenta activa seleccionada');
      return;
    }

    final double monto = double.tryParse(_montoController.text.trim()) ?? (widget.producto.precio ?? 0.0);
    final String? telefonoIngresado = widget.producto.requiereTelefono ? _telefonoController.text.trim() : null;
    final String? referenciaIngresada = widget.producto.requiereReferencia ? _referenciaController.text.trim() : null;
    final logoDataUri = context.read<CatalogoProvider>().getLogo(widget.servicio.idServicio)?.dataUri;

    if (!cuenta.activo) {
      final comprobanteRechazado = ComprobantePago(
        upc: 'CUENTA-INACTIVA',
        estado: 'RECHAZADA',
        mensaje: 'Tu tarjeta/cuenta está apagada. Enciéndela desde "Mi Perfil y Seguridad" para realizar pagos.',
        monto: monto,
        totalCobrado: monto,
        servicio: widget.servicio.servicio,
        producto: widget.producto.producto,
        numeroCuenta: cuenta.numeroCuenta,
        telefono: telefonoIngresado,
        referencia: referenciaIngresada,
        leyenda: widget.producto.leyenda,
      );
      Navigator.of(context).pop();
      showDialog(
        context: context,
        builder: (_) => WebComprobanteDialog(
          comprobante: comprobanteRechazado,
          nombreServicio: widget.servicio.servicio,
          nombreProducto: widget.producto.producto,
          logoDataUri: logoDataUri,
        ),
      );
      return;
    }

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

    final req = RealizarPagoRequest(
      numeroCuenta: cuenta.numeroCuenta,
      idProducto: widget.producto.idProducto,
      telefono: telefonoIngresado,
      referencia: referenciaIngresada,
      monto: monto,
      pin: nipIngresado,
    );

    final comprobante = await pagoProvider.ejecutarPago(
      req,
      nombreServicio: widget.servicio.servicio,
      nombreProducto: widget.producto.producto,
      leyenda: widget.producto.leyenda,
    );

    if (!mounted) return;

    if (comprobante != null) {
      Navigator.of(context).pop();
      showDialog(
        context: context,
        builder: (_) => WebComprobanteDialog(
          comprobante: comprobante.conLeyendaFallback(widget.producto.leyenda),
          nombreServicio: widget.servicio.servicio,
          nombreProducto: widget.producto.producto,
          logoDataUri: logoDataUri,
        ),
      );
    } else {
      AppNotification.showError(
        context,
        message: pagoProvider.errorMessage ?? 'Error al procesar el pago',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogoProvider = context.watch<CatalogoProvider>();
    final pagoProvider = context.watch<PagoProvider>();
    final logo = catalogoProvider.getLogo(widget.servicio.idServicio);
    final cuenta = pagoProvider.selectedCuenta;

    final bool cargandoEstado = !_estadoNipCargado || pagoProvider.isLoadingNip;
    final bool necesitaCrearNip = !cargandoEstado && !pagoProvider.tieneNipConfigurado;
    final bool estaOcupado = pagoProvider.isProcessingPago || pagoProvider.isSavingNip || cargandoEstado;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: WebServiceLogoImage(dataUri: logo?.dataUri, serviceName: widget.servicio.servicio, size: 42),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.producto.producto,
                              style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                            ),
                            Text(
                              widget.servicio.servicio,
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: AppColors.border),

                  if (cuenta != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Cuenta: •••• ${cuenta.numeroCuenta.substring(cuenta.numeroCuenta.length - 4)}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.primary),
                          ),
                          Text(
                            'Saldo: ${CurrencyFormatter.formatMoney(cuenta.saldo)}',
                            style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ],
                      ),
                    ),

                  if (widget.producto.requiereTelefono) ...[
                    Text('${widget.producto.etiquetaCampo}:', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _telefonoController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        hintText: 'Ej. 5512345678',
                        counterText: '',
                        prefixIcon: Icon(Icons.phone_android_rounded),
                      ),
                      validator: (v) => v == null || v.trim().length != 10 ? 'Ingresa exactamente 10 dígitos numéricos' : null,
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (widget.producto.requiereReferencia) ...[
                    Row(
                      children: [
                        Icon(
                          widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS'
                              ? Icons.barcode_reader
                              : Icons.receipt_long_rounded,
                          size: 17,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${widget.producto.etiquetaCampo}:',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS'
                                    ? Icons.view_week_rounded
                                    : Icons.tag_rounded,
                                size: 13,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS'
                                    ? 'Código de barras'
                                    : 'Servicio',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _referenciaController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS'
                          ? TextInputType.number
                          : TextInputType.text,
                      maxLength: widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS' ? 13 : 14,
                      inputFormatters: [
                        widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS'
                            ? FilteringTextInputFormatter.digitsOnly
                            : FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                      ],
                      decoration: InputDecoration(
                        hintText: widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS'
                            ? 'Ej. 7501055311804'
                            : 'Ej. IMDM266777934',
                        helperText: widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS'
                            ? 'Solo números (12 o 13 dígitos · UPC-A / EAN-13)'
                            : 'De 4 a 14 caracteres alfanuméricos sin espacios',
                        counterText: '',
                        prefixIcon: Icon(
                          widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS'
                              ? Icons.barcode_reader
                              : Icons.receipt_long_rounded,
                        ),
                      ),
                      validator: (v) {
                        final val = v?.trim() ?? '';
                        if (val.isEmpty) return 'La referencia es obligatoria';
                        if (widget.producto.modoCaptura == 'PAGO_CODIGO_BARRAS') {
                          if (!RegExp(r'^\d{12,13}$').hasMatch(val)) {
                            return 'El código de barras debe tener 12 o 13 dígitos numéricos';
                          }
                        } else {
                          if (!RegExp(r'^[a-zA-Z0-9]{4,14}$').hasMatch(val)) {
                            return 'Ingresa de 4 a 14 caracteres alfanuméricos sin espacios';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                  ],

                  const Text('Importe (\$ MXN):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _montoController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    enabled: !widget.producto.montoFijo,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    maxLength: 10,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                    ],
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.attach_money_rounded),
                      hintText: '0.00',
                      counterText: '',
                      helperText: (!widget.producto.montoFijo && (widget.producto.precio ?? 0) > 0)
                          ? 'Comisión del servicio: ${CurrencyFormatter.formatMoney(widget.producto.precio)} MXN'
                          : null,
                      fillColor: widget.producto.montoFijo ? AppColors.surfaceVariant : Colors.white,
                    ),
                    validator: (v) {
                      final val = v?.trim() ?? '';
                      if (val.isEmpty) return 'El importe es obligatorio';
                      final n = double.tryParse(val);
                      if (n == null || n <= 0) return 'Ingresa un importe numérico mayor a 0';
                      if (n > 100000) return 'El importe máximo permitido es \$100,000.00';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // Sección de NIP de Seguridad (Crear si es nuevo / Ingresar si ya tiene)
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
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.accent),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.shield_outlined, color: AppColors.accentDark, size: 22),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Crea tu NIP de Seguridad',
                                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Aún no tienes un NIP configurado. Elige un código personal de 4 dígitos para autorizar este y tus futuros pagos.',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text('Nuevo NIP de Seguridad (4 dígitos):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                      validator: (v) => v == null || v.trim().length != 4 ? 'Crea un NIP de 4 dígitos numéricos' : null,
                    ),
                    const SizedBox(height: 12),
                    const Text('Confirmar NIP de Seguridad:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                      validator: (v) {
                        if (v == null || v.trim().length != 4) return 'Confirma tu NIP de 4 dígitos';
                        if (v.trim() != _nipController.text.trim()) return 'Los NIP ingresados no coinciden';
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
                                'Tu NIP está bloqueado temporalmente por intentos fallidos. Intenta nuevamente más tarde.',
                                style: TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Text('NIP de Seguridad (4 dígitos):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                      validator: (v) => v == null || v.trim().length != 4 ? 'Ingresa tu NIP de 4 dígitos' : null,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Puedes modificar tu NIP en cualquier momento desde el apartado Mi Perfil.',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: estaOcupado ? null : () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: (estaOcupado || pagoProvider.nipBloqueado) ? null : _onPagar,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                        child: (pagoProvider.isProcessingPago || pagoProvider.isSavingNip)
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(necesitaCrearNip ? 'Crear NIP y Pagar' : 'Confirmar y Pagar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

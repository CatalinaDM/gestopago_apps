import 'package:flutter/material.dart';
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
  bool _isLoadingNip = false;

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
  }

  @override
  void dispose() {
    _telefonoController.dispose();
    _referenciaController.dispose();
    _montoController.dispose();
    _nipController.dispose();
    super.dispose();
  }

  void _solicitarNipSoftToken() async {
    setState(() => _isLoadingNip = true);
    final pagoProvider = context.read<PagoProvider>();
    final double monto = double.tryParse(_montoController.text.trim()) ?? (widget.producto.precio ?? 0.0);
    final nip = await pagoProvider.obtenerNipTransaccional(monto: monto);
    setState(() => _isLoadingNip = false);

    if (nip != null) {
      _nipController.text = nip;
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usa tu NIP transaccional configurado (ej. 1234)')),
        );
      }
    }
  }

  void _onPagar() async {
    if (!_formKey.currentState!.validate()) return;

    final pagoProvider = context.read<PagoProvider>();
    final cuenta = pagoProvider.selectedCuenta;

    if (cuenta == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No tienes una cuenta activa seleccionada')),
      );
      return;
    }

    final double monto = double.tryParse(_montoController.text.trim()) ?? (widget.producto.precio ?? 0.0);

    final req = RealizarPagoRequest(
      numeroCuenta: cuenta.numeroCuenta,
      idProducto: widget.producto.idProducto,
      telefono: widget.producto.requiereTelefono ? _telefonoController.text.trim() : null,
      referencia: widget.producto.requiereReferencia ? _referenciaController.text.trim() : null,
      monto: monto,
      pin: _nipController.text.trim(),
    );

    final comprobante = await pagoProvider.ejecutarPago(req);

    if (!mounted) return;

    if (comprobante != null) {
      Navigator.of(context).pop(); // Cerrar formulario
      showDialog(
        context: context,
        builder: (_) => WebComprobanteDialog(
          comprobante: comprobante,
          nombreServicio: widget.servicio.servicio,
          nombreProducto: widget.producto.producto,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pagoProvider.errorMessage ?? 'Error al procesar el pago'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogoProvider = context.watch<CatalogoProvider>();
    final pagoProvider = context.watch<PagoProvider>();
    final logo = catalogoProvider.getLogo(widget.servicio.idServicio);
    final cuenta = pagoProvider.selectedCuenta;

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
                      WebServiceLogoImage(dataUri: logo?.dataUri, serviceName: widget.servicio.servicio, size: 50),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.producto.producto, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                            Text(widget.servicio.servicio, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: AppColors.border),

                  if (cuenta != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Cuenta: •••• ${cuenta.numeroCuenta.substring(cuenta.numeroCuenta.length - 4)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('Saldo: ${CurrencyFormatter.formatMoney(cuenta.saldo)}', style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                    ),

                  if (widget.producto.requiereTelefono) ...[
                    const Text('Número de Teléfono (10 dígitos):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _telefonoController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: const InputDecoration(hintText: '5512345678', counterText: '', prefixIcon: Icon(Icons.phone_android_outlined)),
                      validator: (v) => v == null || v.trim().length != 10 ? 'El teléfono debe tener 10 dígitos' : null,
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (widget.producto.requiereReferencia) ...[
                    Text('${widget.producto.etiquetaCampo}:', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _referenciaController,
                      decoration: InputDecoration(hintText: 'Ingresa tu ${widget.producto.etiquetaCampo.toLowerCase()}', prefixIcon: const Icon(Icons.receipt_long_outlined)),
                      validator: (v) => v == null || v.trim().length < 4 ? 'Ingresa una referencia válida' : null,
                    ),
                    const SizedBox(height: 14),
                  ],

                  const Text('Importe (\$ MXN):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _montoController,
                    enabled: !widget.producto.montoFijo,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.attach_money_rounded),
                      hintText: '0.00',
                      fillColor: widget.producto.montoFijo ? AppColors.surfaceVariant : Colors.white,
                    ),
                    validator: (v) {
                      final n = double.tryParse(v ?? '');
                      if (n == null || n <= 0) return 'Monto inválido';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('NIP Transaccional (4 dígitos):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      TextButton.icon(
                        onPressed: _isLoadingNip ? null : _solicitarNipSoftToken,
                        icon: const Icon(Icons.vpn_key_outlined, size: 16),
                        label: const Text('Auto-llenar NIP', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nipController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8),
                    decoration: const InputDecoration(hintText: '••••', counterText: ''),
                    validator: (v) => v == null || v.trim().length != 4 ? 'Ingresa el NIP de 4 dígitos' : null,
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: pagoProvider.isProcessingPago ? null : _onPagar,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                        child: pagoProvider.isProcessingPago
                            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Confirmar y Pagar'),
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


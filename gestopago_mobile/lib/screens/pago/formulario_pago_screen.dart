import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import '../../widgets/service_logo_image.dart';
import 'confirmacion_pago_modal.dart';
import 'comprobante_screen.dart';

class FormularioPagoScreen extends StatefulWidget {
  final Producto producto;
  final Servicio servicio;

  const FormularioPagoScreen({
    super.key,
    required this.producto,
    required this.servicio,
  });

  @override
  State<FormularioPagoScreen> createState() => _FormularioPagoScreenState();
}

class _FormularioPagoScreenState extends State<FormularioPagoScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _referenciaController = TextEditingController();
  final TextEditingController _montoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Precargar monto fijo si aplica
    if (widget.producto.montoFijo && widget.producto.precio != null) {
      _montoController.text = widget.producto.precio!.toStringAsFixed(2);
    }

    // Datos por defecto para pruebas rápidas según el modo de captura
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
    super.dispose();
  }

  void _abrirConfirmacion() {
    if (!_formKey.currentState!.validate()) return;

    final pagoProvider = context.read<PagoProvider>();
    final cuenta = pagoProvider.selectedCuenta;

    if (cuenta == null) {
      AppNotification.showWarning(context, message: 'No tienes una cuenta bancaria activa seleccionada');
      return;
    }

    final double monto = double.tryParse(_montoController.text.trim()) ?? (widget.producto.precio ?? 0.0);
    final String? telefonoIngresado = widget.producto.requiereTelefono ? _telefonoController.text.trim() : null;
    final String? referenciaIngresada = widget.producto.requiereReferencia ? _referenciaController.text.trim() : null;

    if (!cuenta.activo) {
      final logoDataUri = context.read<CatalogoProvider>().getLogo(widget.servicio.idServicio)?.dataUri;
      final comprobanteRechazado = ComprobantePago(
        upc: 'CUENTA-INACTIVA',
        estado: 'RECHAZADA',
        mensaje: 'Tu tarjeta/cuenta está apagada. Enciéndela desde "Mi Cuenta" para poder realizar pagos.',
        monto: monto,
        totalCobrado: monto,
        servicio: widget.servicio.servicio,
        producto: widget.producto.producto,
        numeroCuenta: cuenta.numeroCuenta,
        telefono: telefonoIngresado,
        referencia: referenciaIngresada,
        leyenda: widget.producto.leyenda,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ComprobanteScreen(
            comprobante: comprobanteRechazado,
            nombreServicio: widget.servicio.servicio,
            nombreProducto: widget.producto.producto,
            logoDataUri: logoDataUri,
          ),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ConfirmacionPagoModal(
        producto: widget.producto,
        servicio: widget.servicio,
        numeroCuenta: cuenta.numeroCuenta,
        telefono: telefonoIngresado,
        referencia: referenciaIngresada,
        monto: monto,
        onConfirmar: (nip) => _procesarPago(nip, cuenta.numeroCuenta, monto),
      ),
    );
  }

  void _procesarPago(String nip, String numeroCuenta, double monto) async {
    final pagoProvider = context.read<PagoProvider>();

    final req = RealizarPagoRequest(
      numeroCuenta: numeroCuenta,
      idProducto: widget.producto.idProducto,
      telefono: widget.producto.requiereTelefono ? _telefonoController.text.trim() : null,
      referencia: widget.producto.requiereReferencia ? _referenciaController.text.trim() : null,
      monto: monto,
      pin: nip,
    );

    final comprobante = await pagoProvider.ejecutarPago(
      req,
      nombreServicio: widget.servicio.servicio,
      nombreProducto: widget.producto.producto,
      leyenda: widget.producto.leyenda,
    );

    if (!mounted) return;

    if (comprobante != null) {
      final logoDataUri = context.read<CatalogoProvider>().getLogo(widget.servicio.idServicio)?.dataUri;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ComprobanteScreen(
            comprobante: comprobante.conLeyendaFallback(widget.producto.leyenda),
            nombreServicio: widget.servicio.servicio,
            nombreProducto: widget.producto.producto,
            logoDataUri: logoDataUri,
          ),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.servicio.servicio),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Encabezado Producto y Logo
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        ServiceLogoImage(
                          dataUri: logo?.dataUri,
                          serviceName: widget.servicio.servicio,
                          size: 52,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.producto.producto,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.servicio.servicio,
                                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                              ),
                              if (widget.producto.precio != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.formatMoney(widget.producto.precio),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Selector de Cuenta Origen
                if (cuenta != null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.credit_card_outlined, color: AppColors.primary),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Cuenta de Cargo:', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                Text(
                                  '•••• ${cuenta.numeroCuenta.substring(cuenta.numeroCuenta.length - 4)}',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Saldo Disponible:', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            Text(
                              CurrencyFormatter.formatMoney(cuenta.saldo),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.success),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),

                // Campo Teléfono (si aplica)
                if (widget.producto.requiereTelefono) ...[
                  const Text('Número de Teléfono (10 dígitos):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _telefonoController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: const InputDecoration(
                      hintText: '5512345678',
                      counterText: '',
                      prefixIcon: Icon(Icons.phone_android_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length != 10) return 'El teléfono debe tener exactamente 10 dígitos';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Campo Referencia (si aplica)
                if (widget.producto.requiereReferencia) ...[
                  Text(
                    '${widget.producto.etiquetaCampo}:',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _referenciaController,
                    decoration: InputDecoration(
                      hintText: 'Ingresa tu ${widget.producto.etiquetaCampo.toLowerCase()}',
                      prefixIcon: const Icon(Icons.receipt_long_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'La referencia es obligatoria';
                      if (v.trim().length < 4) return 'Mínimo 4 caracteres requeridos';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Campo Monto
                const Text('Importe a Pagar (\$ MXN):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _montoController,
                  enabled: !widget.producto.montoFijo,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.attach_money_rounded),
                    hintText: '0.00',
                    filled: true,
                    fillColor: widget.producto.montoFijo ? AppColors.surfaceVariant : Colors.white,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'El monto es obligatorio';
                    final n = double.tryParse(v.trim());
                    if (n == null || n <= 0) return 'Ingresa un monto válido mayor a 0';
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                ElevatedButton(
                  onPressed: pagoProvider.isProcessingPago ? null : _abrirConfirmacion,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: pagoProvider.isProcessingPago
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Continuar a Confirmación', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


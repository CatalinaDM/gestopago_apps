import 'package:flutter/material.dart';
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoadingNip = false;

  @override
  void dispose() {
    _nipController.dispose();
    super.dispose();
  }

  void _solicitarNipSoftToken() async {
    setState(() => _isLoadingNip = true);
    final pagoProvider = context.read<PagoProvider>();
    final nip = await pagoProvider.obtenerNipTransaccional(monto: widget.monto);
    setState(() => _isLoadingNip = false);

    if (nip != null) {
      _nipController.text = nip;
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usa tu NIP de 4 dígitos configurado (ej. 1234)')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
              const Row(
                children: [
                  Icon(Icons.shield_outlined, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'Confirmar Operación',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Resumen
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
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
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Input NIP Transaccional
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'NIP Transaccional (4 dígitos):',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  TextButton.icon(
                    onPressed: _isLoadingNip ? null : _solicitarNipSoftToken,
                    icon: _isLoadingNip
                        ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.vpn_key_outlined, size: 16, color: AppColors.accentDark),
                    label: const Text('Auto-llenar NIP', style: TextStyle(fontSize: 12, color: AppColors.accentDark)),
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
                decoration: const InputDecoration(
                  hintText: '••••',
                  counterText: '',
                  prefixIcon: Icon(Icons.pin_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().length != 4) {
                    return 'Ingresa los 4 dígitos del NIP';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          Navigator.of(context).pop();
                          widget.onConfirmar(_nipController.text.trim());
                        }
                      },
                      child: const Text('Confirmar y Pagar'),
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


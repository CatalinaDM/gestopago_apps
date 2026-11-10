import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';

class WebComprobanteDialog extends StatelessWidget {
  final ComprobantePago comprobante;
  final String nombreServicio;
  final String nombreProducto;

  const WebComprobanteDialog({
    super.key,
    required this.comprobante,
    required this.nombreServicio,
    required this.nombreProducto,
  });

  @override
  Widget build(BuildContext context) {
    final isExitoso = comprobante.isExitoso;
    final isPendiente = comprobante.isPendiente;

    final Color statusColor = isExitoso
        ? AppColors.success
        : (isPendiente ? AppColors.warning : AppColors.error);

    final IconData statusIcon = isExitoso
        ? Icons.check_circle_rounded
        : (isPendiente ? Icons.access_time_rounded : Icons.cancel_rounded);

    final String statusTitle = isExitoso
        ? '¡Pago Confirmado con Éxito!'
        : (isPendiente ? 'Operación en Revisión' : 'Pago No Realizado');

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Icon(statusIcon, size: 56, color: statusColor),
                    const SizedBox(height: 10),
                    Text(
                      statusTitle,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: statusColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormatter.formatMoney(comprobante.totalCobrado ?? comprobante.monto),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    if (comprobante.mensaje != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        comprobante.mensaje!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (comprobante.pinEntregado != null && comprobante.pinEntregado!.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('PIN / CÓDIGO:', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(
                        comprobante.pinEntregado!,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22, letterSpacing: 4),
                      ),
                    ],
                  ),
                ),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildRow('Servicio', nombreServicio),
                    _buildRow('Producto', nombreProducto),
                    _buildRow('Folio Interno (UPC)', comprobante.upc),
                    if (comprobante.numAutorizacion != null) _buildRow('No. Autorización', comprobante.numAutorizacion!),
                    if (comprobante.folio != null) _buildRow('Folio Proveedor', comprobante.folio!),
                    _buildRow('Fecha y Hora', CurrencyFormatter.formatDate(comprobante.fechaHora)),
                    if (comprobante.saldoPosterior != null)
                      _buildRow('Saldo Restante', CurrencyFormatter.formatMoney(comprobante.saldoPosterior)),
                  ],
                ),
              ),

              if (comprobante.leyenda != null && comprobante.leyenda!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(comprobante.leyenda!, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cerrar Comprobante'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}


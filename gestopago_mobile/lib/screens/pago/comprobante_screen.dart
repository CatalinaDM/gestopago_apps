import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';

class ComprobanteScreen extends StatelessWidget {
  final ComprobantePago comprobante;
  final String nombreServicio;
  final String nombreProducto;

  const ComprobanteScreen({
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
        ? '¡Pago Confirmado!'
        : (isPendiente ? 'Operación en Revisión' : 'Pago No Realizado');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comprobante de Operación'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Encabezado de Estado
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Icon(statusIcon, size: 64, color: statusColor),
                    const SizedBox(height: 12),
                    Text(
                      statusTitle,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      CurrencyFormatter.formatMoney(comprobante.totalCobrado ?? comprobante.monto),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    if (comprobante.mensaje != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        comprobante.mensaje!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // PIN Entregado (Para pines prepagados como Netflix, Spotify, etc.)
              if (comprobante.pinEntregado != null && comprobante.pinEntregado!.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'PIN / CÓDIGO DE REGALO:',
                        style: TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        comprobante.pinEntregado!,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                ),

              // Detalles del Ticket
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _buildTicketRow('Servicio', nombreServicio),
                      _buildDivider(),
                      _buildTicketRow('Producto', nombreProducto),
                      _buildDivider(),
                      _buildTicketRow('Folio Interno (UPC)', comprobante.upc),
                      if (comprobante.numAutorizacion != null) ...[
                        _buildDivider(),
                        _buildTicketRow('No. Autorización', comprobante.numAutorizacion!),
                      ],
                      if (comprobante.folio != null) ...[
                        _buildDivider(),
                        _buildTicketRow('Folio Proveedor', comprobante.folio!),
                      ],
                      _buildDivider(),
                      _buildTicketRow('Fecha y Hora', CurrencyFormatter.formatDate(comprobante.fechaHora)),
                      if (comprobante.saldoPosterior != null) ...[
                        _buildDivider(),
                        _buildTicketRow('Saldo Restante', CurrencyFormatter.formatMoney(comprobante.saldoPosterior)),
                      ],
                    ],
                  ),
                ),
              ),

              if (comprobante.leyenda != null && comprobante.leyenda!.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    comprobante.leyenda!,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3),
                  ),
                ),
              ],

              const SizedBox(height: 28),

              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
                },
                child: const Text('Volver al Inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTicketRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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

  Widget _buildDivider() => const Divider(height: 16, thickness: 0.8, color: AppColors.border);
}


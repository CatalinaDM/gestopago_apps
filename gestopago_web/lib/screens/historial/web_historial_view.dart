import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';

class WebHistorialView extends StatefulWidget {
  const WebHistorialView({super.key});

  @override
  State<WebHistorialView> createState() => _WebHistorialViewState();
}

class _WebHistorialViewState extends State<WebHistorialView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PagoProvider>().cargarHistorial();
    });
  }

  void _mostrarDetalle(HistorialCompra item) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.nombreServicio, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          Text(item.nombreProducto, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatMoney(item.totalCobrado),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.border),
                _buildRow('Folio Interno (UPC)', item.upc),
                if (item.numAutorizacion != null) _buildRow('No. Autorización', item.numAutorizacion!),
                if (item.folio != null) _buildRow('Folio Proveedor', item.folio!),
                if (item.referencia != null && item.referencia!.isNotEmpty) _buildRow('Referencia', item.referencia!),
                if (item.telefono != null && item.telefono!.isNotEmpty) _buildRow('Teléfono', item.telefono!),
                _buildRow('Fecha y Hora', CurrencyFormatter.formatDate(item.fechaHora)),
                _buildRow('Estatus Operacional', item.estado),
                if (item.pin != null && item.pin!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('PIN Entregado:', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
                        Text(item.pin!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                  ),
                ],
                if (item.leyenda != null && item.leyenda!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(item.leyenda!, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cerrar'),
                ),
              ],
            ),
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
          Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pagoProvider = context.watch<PagoProvider>();

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Historial de Compras Exitosas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  Text('Operaciones confirmadas en tiempo real contra GestoPago', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Actualizar historial',
                onPressed: () => pagoProvider.cargarHistorial(),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Expanded(
            child: pagoProvider.isLoading && pagoProvider.historial.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : pagoProvider.historial.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long_outlined, size: 64, color: AppColors.textMuted.withValues(alpha: 0.5)),
                            const SizedBox(height: 14),
                            const Text('No hay compras exitosas registradas aún', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
                          ],
                        ),
                      )
                    : Card(
                        child: ListView.separated(
                          padding: const EdgeInsets.all(8),
                          itemCount: pagoProvider.historial.length,
                          separatorBuilder: (ctx, i) => const Divider(height: 1, color: AppColors.border),
                          itemBuilder: (ctx, i) {
                            final item = pagoProvider.historial[i];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: AppColors.successBackground, borderRadius: BorderRadius.circular(8)),
                                child: const Icon(Icons.check_circle_outline, color: AppColors.success),
                              ),
                              title: Text(item.nombreServicio, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              subtitle: Text(
                                '${item.nombreProducto} • Folio: ${item.upc} • ${CurrencyFormatter.formatDate(item.fechaHora)}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    CurrencyFormatter.formatMoney(item.totalCobrado),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 14),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      backgroundColor: AppColors.surfaceVariant,
                                      foregroundColor: AppColors.primary,
                                    ),
                                    onPressed: () => _mostrarDetalle(item),
                                    child: const Text('Ver Detalle', style: TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}


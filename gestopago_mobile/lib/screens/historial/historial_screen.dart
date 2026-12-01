import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  String _filtroEstado = 'TODAS';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PagoProvider>().cargarHistorial();
    });
  }

  void _copiar(String valor, String etiqueta) {
    Clipboard.setData(ClipboardData(text: valor));
    AppNotification.showSuccess(context, message: '$etiqueta copiado al portapapeles');
  }

  List<HistorialCompra> _filtrar(List<HistorialCompra> items) {
    if (_filtroEstado == 'APROBADAS') return items.where((e) => e.isExitosa).toList();
    if (_filtroEstado == 'RECHAZADAS') return items.where((e) => e.isRechazada).toList();
    return items;
  }

  void _mostrarDetalle(HistorialCompra item) {
    final bool isExitosa = item.isExitosa;
    final bool isRechazada = item.isRechazada;

    final Color statusColor = isRechazada
        ? AppColors.error
        : (isExitosa ? AppColors.success : AppColors.warning);
    final Color statusBg = isRechazada
        ? AppColors.errorBackground
        : (isExitosa ? AppColors.successBackground : AppColors.warningBackground);
    final Color statusBorder = isRechazada
        ? const Color(0xFFFECACA)
        : (isExitosa ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A));
    final IconData statusIcon = isRechazada
        ? Icons.cancel_rounded
        : (isExitosa ? Icons.check_circle_rounded : Icons.schedule_rounded);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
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
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: statusBorder)),
                    child: Icon(statusIcon, color: statusColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.nombreServicio, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        Text(item.nombreProducto, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.formatMoney(item.totalCobrado),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isRechazada ? AppColors.error : AppColors.primary,
                          decoration: isRechazada ? TextDecoration.lineThrough : null,
                          decorationColor: AppColors.error,
                        ),
                      ),
                      Text(
                        item.estadoLabel,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 24, color: AppColors.border),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildDetailRow('Folio Operación', '#${item.id}'),
                    _buildDetailRow('Llave (UPC)', item.upc, highlight: true, onCopy: () => _copiar(item.upc, 'UPC')),
                    _buildDetailRow(
                      'No. Autorización',
                      isRechazada
                          ? 'No generada'
                          : (item.numAutorizacion != null && item.numAutorizacion!.isNotEmpty ? item.numAutorizacion! : 'No generada'),
                      valueColor: isRechazada ? AppColors.error : AppColors.textPrimary,
                    ),
                    if (item.folio != null && item.folio!.isNotEmpty) _buildDetailRow('Folio Proveedor', item.folio!),
                    if (item.referencia != null && item.referencia!.isNotEmpty) _buildDetailRow('Referencia', item.referencia!),
                    if (item.telefono != null && item.telefono!.isNotEmpty) _buildDetailRow('Teléfono', item.telefono!),
                    _buildDetailRow('Fecha y Hora', CurrencyFormatter.formatDate(item.fechaHora)),
                    _buildDetailRow('Estatus', item.estadoLabel, valueColor: statusColor),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: statusBorder)),
                child: Text(
                  isRechazada
                      ? 'Operación rechazada. No se aplicó ningún cargo a tu cuenta.\n${item.mensajeAmigable}'
                      : (isExitosa ? item.mensajeAmigable : 'Operación en revisión. ${item.mensajeAmigable}'),
                  style: TextStyle(
                    fontSize: 12,
                    color: isRechazada
                        ? const Color(0xFF991B1B)
                        : (isExitosa ? const Color(0xFF065F46) : const Color(0xFF92400E)),
                  ),
                ),
              ),
              if (item.pin != null && item.pin!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('PIN ENTREGADO', style: TextStyle(color: AppColors.accent, fontSize: 10.5, fontWeight: FontWeight.w700)),
                          SelectableText(item.pin!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'monospace')),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, color: AppColors.accent, size: 18),
                        onPressed: () => _copiar(item.pin!, 'PIN'),
                      ),
                    ],
                  ),
                ),
              ],
              if (item.leyenda != null && item.leyenda!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LEYENDA DEL SERVICIO',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.leyenda!.trim(),
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool highlight = false, Color? valueColor, VoidCallback? onCopy}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: valueColor ?? (highlight ? AppColors.accentDark : AppColors.textPrimary),
                      fontFamily: highlight ? 'monospace' : null,
                    ),
                  ),
                ),
                if (onCopy != null) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: onCopy,
                    child: const Icon(Icons.copy_rounded, size: 14, color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pagoProvider = context.watch<PagoProvider>();
    final itemsFiltrados = _filtrar(pagoProvider.historial);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Historial de Operaciones'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                _chip('TODAS', 'Todas'),
                const SizedBox(width: 8),
                _chip('APROBADAS', 'Aprobadas'),
                const SizedBox(width: 8),
                _chip('RECHAZADAS', 'Rechazadas'),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => pagoProvider.cargarHistorial(),
              child: pagoProvider.isLoading && pagoProvider.historial.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : itemsFiltrados.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 120),
                            Icon(Icons.receipt_long_outlined, size: 60, color: AppColors.textMuted.withValues(alpha: 0.5)),
                            const SizedBox(height: 12),
                            const Text('No hay operaciones en esta vista', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            const Text('Aquí aparecerán tus tickets aprobados y rechazados', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: itemsFiltrados.length,
                          itemBuilder: (ctx, index) {
                            final item = itemsFiltrados[index];
                            final bool isRechazada = item.isRechazada;
                            final bool isExitosa = item.isExitosa;
                            final Color color = isRechazada
                                ? AppColors.error
                                : (isExitosa ? AppColors.success : AppColors.warning);
                            final Color bg = isRechazada
                                ? AppColors.errorBackground
                                : (isExitosa ? AppColors.successBackground : AppColors.warningBackground);
                            final IconData icon = isRechazada
                                ? Icons.cancel_rounded
                                : (isExitosa ? Icons.check_circle_rounded : Icons.schedule_rounded);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => _mostrarDetalle(item),
                                  child: IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Container(width: 4, color: color),
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.all(14),
                                            child: Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.all(10),
                                                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                                                  child: Icon(icon, color: color, size: 22),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(item.nombreServicio, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: AppColors.primary)),
                                                      const SizedBox(height: 2),
                                                      Text(item.nombreProducto, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                                      const SizedBox(height: 2),
                                                      Text(CurrencyFormatter.formatDate(item.fechaHora), style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                                    ],
                                                  ),
                                                ),
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      CurrencyFormatter.formatMoney(item.totalCobrado),
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.w800,
                                                        fontSize: 15,
                                                        color: isRechazada ? AppColors.error : AppColors.primary,
                                                        decoration: isRechazada ? TextDecoration.lineThrough : null,
                                                        decorationColor: AppColors.error,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                                                      child: Text(item.estadoLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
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

  Widget _chip(String value, String label) {
    final selected = _filtroEstado == value;
    return FilterChip(
      selected: selected,
      label: Text(label),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12,
      ),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      checkmarkColor: AppColors.accent,
      onSelected: (_) => setState(() => _filtroEstado = value),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';

class WebHistorialView extends StatefulWidget {
  const WebHistorialView({super.key});

  @override
  State<WebHistorialView> createState() => _WebHistorialViewState();
}

class _WebHistorialViewState extends State<WebHistorialView> {
  String _filtroEstado = 'TODAS'; // TODAS, APROBADAS, RECHAZADAS

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PagoProvider>().cargarHistorial();
    });
  }

  void _copiarTexto(String valor, String etiqueta) {
    Clipboard.setData(ClipboardData(text: valor));
    AppNotification.showSuccess(context, message: '$etiqueta copiado al portapapeles');
  }

  List<HistorialCompra> _filtrar(List<HistorialCompra> items) {
    if (_filtroEstado == 'APROBADAS') {
      return items.where((e) => e.isExitosa).toList();
    }
    if (_filtroEstado == 'RECHAZADAS') {
      return items.where((e) => e.isRechazada).toList();
    }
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

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 470),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD6E0DA)),
            ),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(22, 18, 16, 18),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border(
                        bottom: BorderSide(color: AppColors.accent, width: 3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.receipt_long_rounded, color: AppColors.accent, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.nombreServicio,
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                item.nombreProducto,
                                style: const TextStyle(color: Color(0xFFD6E0DA), fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white70),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: statusBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, size: 16, color: statusColor),
                                const SizedBox(width: 6),
                                Text(
                                  isRechazada
                                      ? 'OPERACIÓN RECHAZADA'
                                      : (isExitosa ? 'PAGO CONFIRMADO' : 'EN REVISIÓN'),
                                  style: TextStyle(color: statusColor, fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 0.4),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${CurrencyFormatter.formatMoney(item.totalCobrado)} MXN',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: isRechazada ? AppColors.error : AppColors.primary,
                            decoration: isRechazada ? TextDecoration.lineThrough : null,
                            decorationColor: AppColors.error,
                            decorationThickness: 2.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              _buildRow('Folio de Operación', '#${item.id}', bold: true),
                              const Divider(height: 12),
                              _buildRow('Llave de Transacción (UPC)', item.upc, highlight: true, onCopy: () => _copiarTexto(item.upc, 'UPC')),
                              const Divider(height: 12),
                              _buildRow(
                                'No. de Autorización',
                                isRechazada
                                    ? 'No generada'
                                    : (item.numAutorizacion != null && item.numAutorizacion!.isNotEmpty
                                        ? item.numAutorizacion!
                                        : 'No generada'),
                                valueColor: isRechazada ? AppColors.error : AppColors.textPrimary,
                              ),
                              if (item.folio != null && item.folio!.isNotEmpty) ...[
                                const Divider(height: 12),
                                _buildRow('Folio Proveedor', item.folio!),
                              ],
                              if (item.referencia != null && item.referencia!.isNotEmpty) ...[
                                const Divider(height: 12),
                                _buildRow('Referencia', item.referencia!),
                              ],
                              if (item.telefono != null && item.telefono!.isNotEmpty) ...[
                                const Divider(height: 12),
                                _buildRow('Teléfono', item.telefono!),
                              ],
                              const Divider(height: 12),
                              _buildRow('Fecha y Hora', CurrencyFormatter.formatDate(item.fechaHora)),
                              const Divider(height: 12),
                              _buildRow('Estatus', item.estadoLabel, valueColor: statusColor, bold: true),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: statusBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info_outline_rounded, size: 17, color: statusColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isRechazada
                                      ? 'Operación rechazada. No se aplicó ningún cargo a tu cuenta.\n${item.mensajeAmigable}'
                                      : (isExitosa
                                          ? item.mensajeAmigable
                                          : 'Operación en revisión. ${item.mensajeAmigable}'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.35,
                                    color: isRechazada
                                        ? const Color(0xFF991B1B)
                                        : (isExitosa ? const Color(0xFF065F46) : const Color(0xFF92400E)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (item.pin != null && item.pin!.isNotEmpty) ...[
                          const SizedBox(height: 14),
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
                                    const SizedBox(height: 2),
                                    SelectableText(item.pin!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'monospace')),
                                  ],
                                ),
                                IconButton(
                                  icon: const Icon(Icons.copy_rounded, color: AppColors.accent, size: 18),
                                  tooltip: 'Copiar PIN',
                                  onPressed: () => _copiarTexto(item.pin!, 'PIN'),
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
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Cerrar Comprobante'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value, {
    bool highlight = false,
    bool bold = false,
    Color? valueColor,
    VoidCallback? onCopy,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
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
                      fontWeight: (highlight || bold) ? FontWeight.w700 : FontWeight.w600,
                      color: valueColor ?? (highlight ? AppColors.accentDark : AppColors.textPrimary),
                      fontFamily: highlight ? 'monospace' : null,
                    ),
                  ),
                ),
                if (onCopy != null) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: onCopy,
                    borderRadius: BorderRadius.circular(6),
                    child: const Padding(
                      padding: EdgeInsets.all(3),
                      child: Icon(Icons.copy_rounded, size: 14, color: AppColors.textSecondary),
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

  @override
  Widget build(BuildContext context) {
    final pagoProvider = context.watch<PagoProvider>();
    final itemsFiltrados = _filtrar(pagoProvider.historial);

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Historial de Operaciones',
                      style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.3),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Consulta los comprobantes de tus pagos aprobados y rechazados en GestoPago',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Actualizar'),
                  onPressed: () => pagoProvider.cargarHistorial(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Filtros rápidos: Todas / Aprobadas / Rechazadas
          Wrap(
            spacing: 8,
            children: [
              _buildFilterChip('TODAS', 'Todas (${pagoProvider.historial.length})'),
              _buildFilterChip(
                'APROBADAS',
                'Aprobadas (${pagoProvider.historial.where((e) => e.isExitosa).length})',
              ),
              _buildFilterChip(
                'RECHAZADAS',
                'Rechazadas (${pagoProvider.historial.where((e) => e.isRechazada).length})',
              ),
            ],
          ),
          const SizedBox(height: 14),

          Expanded(
            child: pagoProvider.isLoading && pagoProvider.historial.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : itemsFiltrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long_outlined, size: 60, color: AppColors.textMuted.withValues(alpha: 0.5)),
                            const SizedBox(height: 14),
                            const Text('No hay operaciones en esta vista', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            const Text('Tus tickets aprobados y rechazados aparecerán aquí', style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 12),
                        itemCount: itemsFiltrados.length,
                        separatorBuilder: (ctx, i) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) {
                          final item = itemsFiltrados[i];
                          final bool isRechazada = item.isRechazada;
                          final bool isExitosa = item.isExitosa;
                          final Color color = isRechazada
                              ? AppColors.error
                              : (isExitosa ? AppColors.success : AppColors.warning);
                          final Color bg = isRechazada
                              ? AppColors.errorBackground
                              : (isExitosa ? AppColors.successBackground : AppColors.warningBackground);
                          final Color border = isRechazada
                              ? const Color(0xFFFECACA)
                              : (isExitosa ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A));
                          final IconData icon = isRechazada
                              ? Icons.cancel_rounded
                              : (isExitosa ? Icons.check_circle_rounded : Icons.schedule_rounded);

                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border, width: 1),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                hoverColor: AppColors.background,
                                onTap: () => _mostrarDetalle(item),
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      // Franja lateral sutil de estado
                                      Container(width: 4, color: color),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                          child: Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(10),
                                                decoration: BoxDecoration(
                                                  color: bg,
                                                  borderRadius: BorderRadius.circular(12),
                                                  border: Border.all(color: border),
                                                ),
                                                child: Icon(icon, color: color, size: 22),
                                              ),
                                              const SizedBox(width: 14),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Flexible(
                                                          child: Text(
                                                            item.nombreServicio,
                                                            overflow: TextOverflow.ellipsis,
                                                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary),
                                                          ),
                                                        ),
                                                        const SizedBox(width: 8),
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2.5),
                                                          decoration: BoxDecoration(
                                                            color: bg,
                                                            borderRadius: BorderRadius.circular(10),
                                                            border: Border.all(color: border),
                                                          ),
                                                          child: Text(
                                                            item.estadoLabel,
                                                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      '${item.nombreProducto}  ·  UPC: ${item.upc}  ·  ${CurrencyFormatter.formatDate(item.fechaHora)}',
                                                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    CurrencyFormatter.formatMoney(item.totalCobrado),
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w800,
                                                      color: isRechazada ? AppColors.error : AppColors.primary,
                                                      decoration: isRechazada ? TextDecoration.lineThrough : null,
                                                      decorationColor: AppColors.error,
                                                    ),
                                                  ),
                                                  if (isRechazada)
                                                    const Text('Sin cargo', style: TextStyle(fontSize: 10.5, color: AppColors.error, fontWeight: FontWeight.w600)),
                                                ],
                                              ),
                                              const SizedBox(width: 14),
                                              OutlinedButton(
                                                style: OutlinedButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                                ),
                                                onPressed: () => _mostrarDetalle(item),
                                                child: const Text('Ver Ticket', style: TextStyle(fontSize: 12.5)),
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
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final bool selected = _filtroEstado == value;
    return FilterChip(
      selected: selected,
      label: Text(label),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12.5,
      ),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      checkmarkColor: AppColors.accent,
      onSelected: (_) => setState(() => _filtroEstado = value),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';
import '../../widgets/service_logo_image.dart';

class ComprobanteScreen extends StatelessWidget {
  final ComprobantePago comprobante;
  final String nombreServicio;
  final String nombreProducto;
  final String? logoDataUri;

  const ComprobanteScreen({
    super.key,
    required this.comprobante,
    required this.nombreServicio,
    required this.nombreProducto,
    this.logoDataUri,
  });

  void _copiarTexto(BuildContext context, String valor, String etiqueta) {
    Clipboard.setData(ClipboardData(text: valor));
    AppNotification.showSuccess(context, message: '$etiqueta copiado al portapapeles');
  }

  @override
  Widget build(BuildContext context) {
    final isExitoso = comprobante.isExitoso;
    final isRechazado = comprobante.isRechazado;

    final String displayServicio = comprobante.servicio ?? nombreServicio;
    final String displayProducto = comprobante.producto ?? nombreProducto;
    final double displayMonto = comprobante.totalCobrado ?? comprobante.monto ?? 0.0;

    final Color statusColor = isRechazado
        ? AppColors.error
        : (isExitoso ? AppColors.success : AppColors.warning);

    final Color statusBg = isRechazado
        ? AppColors.errorBackground
        : (isExitoso ? AppColors.successBackground : AppColors.warningBackground);

    final Color statusBorder = isRechazado
        ? const Color(0xFFFECACA)
        : (isExitoso ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A));

    final IconData statusIcon = isRechazado
        ? Icons.cancel_rounded
        : (isExitoso ? Icons.check_circle_rounded : Icons.schedule_rounded);

    final String statusBadgeLabel = isRechazado
        ? 'OPERACIÓN RECHAZADA'
        : (isExitoso ? 'PAGO CONFIRMADO' : 'EN REVISIÓN');

    final String estatusText = isRechazado
        ? 'RECHAZADA'
        : (isExitoso ? 'APROBADA' : 'EN REVISIÓN');

    final String folioOp = comprobante.idTransaccion != null
        ? '#${comprobante.idTransaccion}'
        : (comprobante.folio != null && comprobante.folio!.isNotEmpty
            ? '#${comprobante.folio}'
            : 'N/A');

    final String? referencia = (comprobante.referencia != null && comprobante.referencia!.isNotEmpty)
        ? comprobante.referencia
        : (comprobante.telefono != null && comprobante.telefono!.isNotEmpty ? comprobante.telefono : null);

    final String? cuentaEnmascarada = (comprobante.numeroCuenta != null && comprobante.numeroCuenta!.length >= 4)
        ? '•••• ${comprobante.numeroCuenta!.substring(comprobante.numeroCuenta!.length - 4)}'
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Comprobante de Operación'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFD6E0DA), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Encabezado formal GestoPago (#0A2540 + borde acento #00D4B2)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
                          Container(
                            width: 46,
                            height: 46,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                            ),
                            alignment: Alignment.center,
                            child: ServiceLogoImage(
                              dataUri: logoDataUri,
                              serviceName: displayServicio,
                              size: 36,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'GestoPago',
                                  style: TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  displayServicio,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Cuerpo del ticket
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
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
                                    statusBadgeLabel,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          Text(
                            '${CurrencyFormatter.formatMoney(displayMonto)} MXN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: isRechazado ? AppColors.error : AppColors.primary,
                              letterSpacing: -0.6,
                              decoration: isRechazado ? TextDecoration.lineThrough : null,
                              decorationColor: AppColors.error,
                              decorationThickness: 2.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                displayProducto,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),

                          // PIN / Código de regalo (si aplica) con botón Copiar
                          if (comprobante.pinEntregado != null && comprobante.pinEntregado!.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'PIN / CÓDIGO ENTREGADO',
                                          style: TextStyle(
                                            color: AppColors.accent,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        SelectableText(
                                          comprobante.pinEntregado!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 3,
                                            fontFamily: 'monospace',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Copiar PIN',
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                                      foregroundColor: AppColors.accent,
                                    ),
                                    icon: const Icon(Icons.copy_rounded, size: 18),
                                    onPressed: () => _copiarTexto(context, comprobante.pinEntregado!, 'PIN'),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          // Panel estructurado de detalles
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                _buildRow('Folio de Operación', folioOp, bold: true),
                                _buildDivider(),
                                _buildCopyableRow(
                                  context,
                                  'Llave (UPC)',
                                  comprobante.upc,
                                  valueColor: AppColors.accentDark,
                                  copyLabel: 'UPC',
                                ),
                                _buildDivider(),
                                _buildRow(
                                  'No. Autorización',
                                  (comprobante.numAutorizacion != null && comprobante.numAutorizacion!.isNotEmpty)
                                      ? comprobante.numAutorizacion!
                                      : (isRechazado ? 'No generada' : 'N/A'),
                                  valueColor: isRechazado ? AppColors.error : AppColors.textPrimary,
                                  monospace: comprobante.numAutorizacion != null && comprobante.numAutorizacion!.isNotEmpty,
                                ),
                                if (comprobante.folio != null && comprobante.folio!.isNotEmpty) ...[
                                  _buildDivider(),
                                  _buildRow('Folio Proveedor', comprobante.folio!, monospace: true),
                                ],
                                if (referencia != null) ...[
                                  _buildDivider(),
                                  _buildRow('Teléfono / Ref.', referencia, monospace: true),
                                ],
                                if (cuentaEnmascarada != null) ...[
                                  _buildDivider(),
                                  _buildRow('Cuenta', cuentaEnmascarada),
                                ],
                                if ((comprobante.comision ?? 0) > 0) ...[
                                  _buildDivider(),
                                  _buildRow('Importe', CurrencyFormatter.formatMoney(comprobante.monto)),
                                  _buildDivider(),
                                  _buildRow('Comisión', CurrencyFormatter.formatMoney(comprobante.comision)),
                                ],
                                if (isExitoso && comprobante.saldoPosterior != null) ...[
                                  _buildDivider(),
                                  _buildRow(
                                    'Saldo Posterior',
                                    CurrencyFormatter.formatMoney(comprobante.saldoPosterior),
                                    valueColor: AppColors.primary,
                                    bold: true,
                                  ),
                                ],
                                _buildDivider(),
                                _buildRow('Fecha y Hora', CurrencyFormatter.formatDate(comprobante.fechaHora)),
                                _buildDivider(),
                                _buildRow('Estatus', estatusText, valueColor: statusColor, bold: true),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: statusBorder),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.info_outline_rounded, size: 18, color: statusColor),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    isRechazado
                                        ? 'Operación rechazada. No se aplicó ningún cargo a tu cuenta.\nMotivo: ${comprobante.mensajeAmigable}'
                                        : (isExitoso
                                            ? comprobante.mensajeAmigable
                                            : 'Tu operación se encuentra en validación con el proveedor. Consulta el estatus en tu historial.'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.4,
                                      color: isRechazado
                                          ? const Color(0xFF991B1B)
                                          : (isExitoso ? const Color(0xFF065F46) : const Color(0xFF92400E)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (comprobante.leyenda != null && comprobante.leyenda!.trim().isNotEmpty) ...[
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
                                    comprobante.leyenda!.trim(),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 22),

                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                            child: const Text('Volver al Inicio'),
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
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value, {
    Color? valueColor,
    bool bold = false,
    bool monospace = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor ?? AppColors.textPrimary,
                fontFamily: monospace ? 'monospace' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyableRow(
    BuildContext context,
    String label,
    String value, {
    required Color valueColor,
    required String copyLabel,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            flex: 6,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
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
                      color: valueColor,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _copiarTexto(context, value, copyLabel),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.copy_rounded, size: 14, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() => const Divider(
        height: 12,
        thickness: 0.8,
        color: AppColors.border,
      );
}

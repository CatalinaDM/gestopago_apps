import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import '../../widgets/web_service_logo_image.dart';
import '../pago/web_formulario_pago_dialog.dart';

class WebCatalogoView extends StatefulWidget {
  const WebCatalogoView({super.key});

  @override
  State<WebCatalogoView> createState() => _WebCatalogoViewState();
}

class _WebCatalogoViewState extends State<WebCatalogoView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogoProvider>().cargarCategorias();
      context.read<PagoProvider>().cargarCuentas();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _abrirProductosDeServicio(Servicio servicio) async {
    final catalogoProvider = context.read<CatalogoProvider>();
    await catalogoProvider.seleccionarServicio(servicio);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => Consumer<CatalogoProvider>(
        builder: (ctx, catProv, _) {
          final logo = catProv.getLogo(servicio.idServicio);
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580, maxHeight: 540),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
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
                          child: WebServiceLogoImage(dataUri: logo?.dataUri, serviceName: servicio.servicio, size: 42),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                servicio.servicio,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary),
                              ),
                              const Text(
                                'Selecciona el producto o paquete a pagar',
                                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    const Divider(height: 24, color: AppColors.border),
                    Expanded(
                      child: catProv.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : catProv.productos.isEmpty
                              ? const Center(child: Text('No hay productos disponibles'))
                              : ListView.builder(
                                  itemCount: catProv.productos.length,
                                  itemBuilder: (c, i) {
                                    final prod = catProv.productos[i];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      child: ListTile(
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                        title: Text(
                                          prod.producto,
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary),
                                        ),
                                        subtitle: Text(
                                          prod.modoCaptura == 'RECARGA'
                                              ? 'Recarga Telefónica'
                                              : (prod.modoCaptura == 'PREPAGO_PIN'
                                                  ? 'Tarjeta Digital / PIN'
                                                  : ((prod.precio ?? 0) > 0
                                                      ? 'Pago de Servicio · Comisión ${CurrencyFormatter.formatMoney(prod.precio)}'
                                                      : 'Pago de Servicio')),
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              prod.montoFijo && prod.precio != null
                                                  ? CurrencyFormatter.formatMoney(prod.precio)
                                                  : 'Monto libre',
                                              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.primary),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                                          ],
                                        ),
                                        onTap: () {
                                          Navigator.of(ctx).pop();
                                          showDialog(
                                            context: context,
                                            builder: (_) => WebFormularioPagoDialog(
                                              producto: prod,
                                              servicio: servicio,
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalogoProvider = context.watch<CatalogoProvider>();
    final pagoProvider = context.watch<PagoProvider>();
    final perfil = pagoProvider.clientePerfil;
    final authSession = context.watch<AuthProvider>().userSession;
    final String tituloSaludo = perfil != null
        ? perfil.saludoPersonalizado
        : (authSession?.isAdmin == true ? 'Bienvenido, Administrador' : 'Catálogo de Servicios y Recargas');

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado superior con saludo personalizado y barra de búsqueda
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tituloSaludo,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.3),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Selecciona un servicio del catálogo para realizar tu pago de forma inmediata y segura',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 310,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => catalogoProvider.setSearchQuery(val),
                    decoration: InputDecoration(
                      hintText: 'Buscar servicio...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 17),
                              onPressed: () {
                                _searchController.clear();
                                catalogoProvider.setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Chips de categorías
          if (catalogoProvider.categorias.isNotEmpty)
            SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: catalogoProvider.categorias.length,
                itemBuilder: (ctx, i) {
                  final cat = catalogoProvider.categorias[i];
                  final isSelected = catalogoProvider.selectedCategoria?.idCatTipoServicio == cat.idCatTipoServicio;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text('${cat.nombre} (${cat.totalServicios})'),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 12.5,
                      ),
                      backgroundColor: AppColors.surface,
                      selectedColor: AppColors.primary,
                      checkmarkColor: AppColors.accent,
                      side: BorderSide(color: isSelected ? AppColors.primary : const Color(0xFFD6E0DA)),
                      onSelected: (_) => catalogoProvider.seleccionarCategoria(cat),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 18),

          // Grid Responsivo de Servicios
          Expanded(
            child: catalogoProvider.isLoading && catalogoProvider.servicios.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : catalogoProvider.serviciosFiltrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 52, color: AppColors.textMuted.withValues(alpha: 0.6)),
                            const SizedBox(height: 10),
                            const Text(
                              'No hay servicios disponibles con ese filtro',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : LayoutBuilder(
                        builder: (ctx, constraints) {
                          int cols = 4;
                          if (constraints.maxWidth < 800) {
                            cols = 2;
                          } else if (constraints.maxWidth < 1100) {
                            cols = 3;
                          }

                          return GridView.builder(
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              childAspectRatio: 1.32,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: catalogoProvider.serviciosFiltrados.length,
                            itemBuilder: (c, i) {
                              final serv = catalogoProvider.serviciosFiltrados[i];
                              final logo = catalogoProvider.getLogo(serv.idServicio);
                              return Container(
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    hoverColor: AppColors.background,
                                    onTap: () => _abrirProductosDeServicio(serv),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: AppColors.background,
                                              borderRadius: BorderRadius.circular(14),
                                              border: Border.all(color: AppColors.border),
                                            ),
                                            child: WebServiceLogoImage(
                                              dataUri: logo?.dataUri,
                                              serviceName: serv.servicio,
                                              size: 44,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            serv.servicio,
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Pagar servicio',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: AppColors.accentDark,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              SizedBox(width: 3),
                                              Icon(Icons.arrow_forward_rounded, size: 12, color: AppColors.accentDark),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

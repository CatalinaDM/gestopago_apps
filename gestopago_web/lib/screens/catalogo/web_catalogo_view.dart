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
              constraints: const BoxConstraints(maxWidth: 600, maxHeight: 520),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        WebServiceLogoImage(dataUri: logo?.dataUri, serviceName: servicio.servicio, size: 48),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(servicio.servicio, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                              const Text('Selecciona el producto a pagar', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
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
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        title: Text(prod.producto, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        subtitle: Text(
                                          prod.modoCaptura == 'RECARGA'
                                              ? 'Recarga Telefónica'
                                              : (prod.modoCaptura == 'PREPAGO_PIN' ? 'Tarjeta Digital / PIN' : 'Pago de Factura'),
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                        trailing: Text(
                                          prod.precio != null ? CurrencyFormatter.formatMoney(prod.precio) : 'Monto libre',
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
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

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Barra de búsqueda y título
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Catálogo de Servicios y Recargas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    Text('Selecciona un servicio para pagar en tiempo real con GestoPago', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              SizedBox(
                width: 320,
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => catalogoProvider.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Buscar servicio...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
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
          const SizedBox(height: 20),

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
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      backgroundColor: Colors.white,
                      selectedColor: AppColors.primary,
                      checkmarkColor: Colors.white,
                      onSelected: (_) => catalogoProvider.seleccionarCategoria(cat),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 20),

          // Grid Responsivo de Servicios
          Expanded(
            child: catalogoProvider.isLoading && catalogoProvider.servicios.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : catalogoProvider.serviciosFiltrados.isEmpty
                    ? const Center(child: Text('No hay servicios disponibles con ese filtro'))
                    : LayoutBuilder(
                        builder: (ctx, constraints) {
                          // Calcular columnas responsivas (pantallas anchas 4 columnas, medianas 3, pequeñas 2)
                          int cols = 4;
                          if (constraints.maxWidth < 800) {
                            cols = 2;
                          } else if (constraints.maxWidth < 1100) {
                            cols = 3;
                          }

                          return GridView.builder(
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              childAspectRatio: 1.4,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: catalogoProvider.serviciosFiltrados.length,
                            itemBuilder: (c, i) {
                              final serv = catalogoProvider.serviciosFiltrados[i];
                              final logo = catalogoProvider.getLogo(serv.idServicio);
                              return Card(
                                elevation: 1,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => _abrirProductosDeServicio(serv),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        WebServiceLogoImage(dataUri: logo?.dataUri, serviceName: serv.servicio, size: 48),
                                        const SizedBox(height: 10),
                                        Text(
                                          serv.servicio,
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text('Pagar servicio', style: TextStyle(fontSize: 11, color: AppColors.accentDark, fontWeight: FontWeight.w600)),
                                      ],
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


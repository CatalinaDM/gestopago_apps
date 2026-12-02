import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import '../../widgets/service_logo_image.dart';
import '../pago/formulario_pago_screen.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Consumer<CatalogoProvider>(
        builder: (ctx, catProv, child) {
          final logo = catProv.getLogo(servicio.idServicio);
          return Container(
            padding: const EdgeInsets.all(20),
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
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
                    ServiceLogoImage(
                      dataUri: logo?.dataUri,
                      serviceName: servicio.servicio,
                      size: 42,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(servicio.servicio, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const Text('Selecciona el paquete o modalidad', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.border),
                Expanded(
                  child: catProv.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : catProv.productos.isEmpty
                          ? const Center(child: Text('No hay productos disponibles para este servicio'))
                          : ListView.builder(
                              itemCount: catProv.productos.length,
                              itemBuilder: (c, i) {
                                final prod = catProv.productos[i];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                    title: Text(prod.producto, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    subtitle: Text(
                                      prod.modoCaptura == 'RECARGA'
                                          ? 'Recarga de Tiempo Aire'
                                          : (prod.modoCaptura == 'PREPAGO_PIN'
                                              ? 'PIN / Tarjeta Digital'
                                              : ((prod.precio ?? 0) > 0
                                                  ? 'Pago de Recibo · Comisión ${CurrencyFormatter.formatMoney(prod.precio)}'
                                                  : 'Pago de Recibo')),
                                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                    ),
                                    trailing: Text(
                                      prod.montoFijo && prod.precio != null
                                          ? CurrencyFormatter.formatMoney(prod.precio)
                                          : 'Monto libre',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primary),
                                    ),
                                    onTap: () {
                                      Navigator.of(ctx).pop();
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => FormularioPagoScreen(
                                            producto: prod,
                                            servicio: servicio,
                                          ),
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
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalogoProvider = context.watch<CatalogoProvider>();
    final pagoProvider = context.watch<PagoProvider>();
    final authProvider = context.watch<AuthProvider>();
    final cuenta = pagoProvider.selectedCuenta;
    final perfil = pagoProvider.clientePerfil;
    final String saludo = perfil != null
        ? perfil.saludoPersonalizado
        : (authProvider.userSession?.isAdmin == true ? 'Bienvenido, Administrador' : 'GestoPago');

    return Scaffold(
      appBar: AppBar(
        title: Text(saludo),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Banner de Cuenta y Saldo (Tarjeta bancaria formal)
            if (cuenta != null)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: const Border(
                    bottom: BorderSide(color: AppColors.accent, width: 3),
                  ),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withValues(alpha: 0.18), blurRadius: 14, offset: const Offset(0, 6)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                          ),
                          child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.accent, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CUENTA ACTIVA',
                              style: TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '•••• ${cuenta.numeroCuenta.substring(cuenta.numeroCuenta.length - 4)}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14.5),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'SALDO DISPONIBLE',
                          style: TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CurrencyFormatter.formatMoney(cuenta.saldo),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            // Buscador
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => catalogoProvider.setSearchQuery(val),
                decoration: InputDecoration(
                  hintText: 'Buscar servicios (Telcel, CFE, Izzi, Netflix...)',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            catalogoProvider.setSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
            ),

            // Chips Horizontales de Categorías
            if (catalogoProvider.categorias.isNotEmpty)
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: catalogoProvider.categorias.length,
                  itemBuilder: (ctx, i) {
                    final cat = catalogoProvider.categorias[i];
                    final isSelected = catalogoProvider.selectedCategoria?.idCatTipoServicio == cat.idCatTipoServicio;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(cat.nombre),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        backgroundColor: Colors.white,
                        selectedColor: AppColors.primary,
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                        ),
                        onSelected: (_) => catalogoProvider.seleccionarCategoria(cat),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 6),

            // Lista de Servicios con Logos
            Expanded(
              child: catalogoProvider.isLoading && catalogoProvider.servicios.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : catalogoProvider.serviciosFiltrados.isEmpty
                      ? Center(
                          child: Text(
                            catalogoProvider.searchQuery.isNotEmpty
                                ? 'No se encontraron servicios para "${catalogoProvider.searchQuery}"'
                                : 'No hay servicios en esta categoría',
                            style: const TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: catalogoProvider.serviciosFiltrados.length,
                          itemBuilder: (ctx, i) {
                            final serv = catalogoProvider.serviciosFiltrados[i];
                            final logo = catalogoProvider.getLogo(serv.idServicio);
                            return Card(
                              child: ListTile(
                                leading: ServiceLogoImage(
                                  dataUri: logo?.dataUri,
                                  serviceName: serv.servicio,
                                  size: 44,
                                ),
                                title: Text(serv.servicio, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                subtitle: const Text('Disponible para pago o recarga', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textMuted),
                                onTap: () => _abrirProductosDeServicio(serv),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}


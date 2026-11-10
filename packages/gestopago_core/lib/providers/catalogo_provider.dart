import 'package:flutter/foundation.dart';
import '../models/catalogo/categoria.dart';
import '../models/catalogo/producto.dart';
import '../models/catalogo/servicio.dart';
import '../models/catalogo/servicio_logo.dart';
import '../repositories/catalogo_repository.dart';

class CatalogoProvider extends ChangeNotifier {
  final CatalogoRepository catalogoRepository;

  bool _isLoading = false;
  String? _errorMessage;

  List<Categoria> _categorias = [];
  List<Servicio> _servicios = [];
  List<Producto> _productos = [];

  Categoria? _selectedCategoria;
  Servicio? _selectedServicio;
  Producto? _selectedProducto;

  String _searchQuery = '';
  final Map<int, ServicioLogo> _logosCache = {};

  CatalogoProvider({required this.catalogoRepository});

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Categoria> get categorias => _categorias;
  List<Servicio> get servicios => _servicios;
  List<Producto> get productos => _productos;
  Categoria? get selectedCategoria => _selectedCategoria;
  Servicio? get selectedServicio => _selectedServicio;
  Producto? get selectedProducto => _selectedProducto;
  String get searchQuery => _searchQuery;

  List<Servicio> get serviciosFiltrados {
    if (_searchQuery.trim().isEmpty) return _servicios;
    return _servicios.where((s) => s.servicio.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  Future<void> cargarCategorias() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categorias = await catalogoRepository.obtenerCategorias();
      if (_categorias.isNotEmpty && _selectedCategoria == null) {
        await seleccionarCategoria(_categorias.first);
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> seleccionarCategoria(Categoria categoria) async {
    _selectedCategoria = categoria;
    _selectedServicio = null;
    _selectedProducto = null;
    _servicios = [];
    _productos = [];
    _isLoading = true;
    notifyListeners();

    try {
      _servicios = await catalogoRepository.obtenerServiciosPorCategoria(categoria.idCatTipoServicio);
      // Precargar logos de los servicios
      for (final serv in _servicios) {
        _cargarLogoAsync(serv.idServicio);
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> seleccionarServicio(Servicio servicio) async {
    _selectedServicio = servicio;
    _selectedProducto = null;
    _productos = [];
    _isLoading = true;
    notifyListeners();

    try {
      _productos = await catalogoRepository.obtenerProductosPorServicio(servicio.idServicio);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  void seleccionarProducto(Producto producto) {
    _selectedProducto = producto;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  ServicioLogo? getLogo(int idServicio) => _logosCache[idServicio];

  Future<void> _cargarLogoAsync(int idServicio) async {
    if (_logosCache.containsKey(idServicio)) return;
    try {
      final logo = await catalogoRepository.obtenerLogoServicio(idServicio);
      _logosCache[idServicio] = logo;
      notifyListeners();
    } catch (_) {}
  }
}


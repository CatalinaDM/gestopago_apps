import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/registro_screen.dart';
import 'screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = SecureStorageService();

  late final AuthProvider authProvider;

  final apiClient = ApiClient(
    storageService: storageService,
    onSessionRevoked: (mensaje) {
      authProvider.notificarSesionRevocada(mensaje);
    },
  );

  final authRepo = AuthRepository(apiClient: apiClient);
  final catalogoRepo = CatalogoRepository(apiClient: apiClient);
  final pagoRepo = PagoRepository(apiClient: apiClient);
  final adminRepo = AdminRepository(apiClient: apiClient);

  authProvider = AuthProvider(
    authRepository: authRepo,
    storageService: storageService,
  );

  final catalogoProvider = CatalogoProvider(catalogoRepository: catalogoRepo);
  final pagoProvider = PagoProvider(pagoRepository: pagoRepo);
  final adminProvider = AdminProvider(adminRepository: adminRepo);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: catalogoProvider),
        ChangeNotifierProvider.value(value: pagoProvider),
        ChangeNotifierProvider.value(value: adminProvider),
      ],
      child: const GestoPagoMobileApp(),
    ),
  );
}

class GestoPagoMobileApp extends StatelessWidget {
  const GestoPagoMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GestoPago Móvil',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginScreen(),
        '/registro': (_) => const RegistroScreen(),
        '/home': (_) => const HomeScreen(),
      },
    );
  }
}

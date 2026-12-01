import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';
import 'screens/auth/web_login_screen.dart';
import 'screens/auth/web_registro_screen.dart';
import 'screens/dashboard/web_dashboard_layout.dart';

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
      child: const GestoPagoWebApp(),
    ),
  );
}

class GestoPagoWebApp extends StatelessWidget {
  const GestoPagoWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GestoPago Web Portal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/login',
      routes: {
        '/login': (_) => const WebLoginScreen(),
        '/registro': (_) => const WebRegistroScreen(),
        '/dashboard': (_) => const WebDashboardLayout(),
      },
    );
  }
}

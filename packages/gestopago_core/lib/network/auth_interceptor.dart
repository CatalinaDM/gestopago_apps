import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorageService storageService;
  final Function(String mensaje)? onSessionRevoked;

  AuthInterceptor({
    required this.storageService,
    this.onSessionRevoked,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await storageService.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      final data = err.response?.data;
      String? codigo;
      String? mensaje;

      if (data is Map) {
        codigo = data['codigo']?.toString();
        mensaje = data['mensaje']?.toString();
      }

      // Código AUTH-009: Sesión revocada en el servidor por login en otro dispositivo
      if (codigo == 'AUTH-009' || (mensaje != null && mensaje.toLowerCase().contains('otro dispositivo'))) {
        onSessionRevoked?.call(mensaje ?? 'Tu sesión ha sido finalizada porque se inició sesión en otro dispositivo.');
      }
    }
    handler.next(err);
  }
}


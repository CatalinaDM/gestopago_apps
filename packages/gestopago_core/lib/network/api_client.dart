import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_constants.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';

class ApiClient {
  late final Dio dio;
  final SecureStorageService storageService;

  ApiClient({
    required this.storageService,
    String? baseUrl,
    Function(String mensaje)? onSessionRevoked,
  }) {
    // Si corre en emulador Android local, usa 10.0.2.2 en lugar de localhost
    String effectiveBaseUrl = baseUrl ?? ApiConstants.baseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android && effectiveBaseUrl.contains('localhost')) {
      effectiveBaseUrl = effectiveBaseUrl.replaceAll('localhost', '10.0.2.2');
    }

    dio = Dio(
      BaseOptions(
        baseUrl: effectiveBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 25),
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      AuthInterceptor(
        storageService: storageService,
        onSessionRevoked: onSessionRevoked,
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => debugPrint('[API] $obj'),
        ),
      );
    }
  }
}


import 'package:dio/dio.dart';
import 'app_config.dart';

class ApiClient {
  late final Dio dio;
  final AppConfig _config = AppConfig();

  ApiClient() {
    // Obtener configuración desde .env
    final baseUrl = _config.apiBaseUrl;
    final connectTimeout = _config.apiConnectTimeout;
    final receiveTimeout = _config.apiReceiveTimeout;
    final enableLogs = _config.apiEnableLogs;

    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: Duration(seconds: connectTimeout),
        receiveTimeout: Duration(seconds: receiveTimeout),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Agregar interceptor de logs solo si está habilitado
    if (enableLogs) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: true,
          responseHeader: false,
          error: true,
        ),
      );
    }

    // Interceptor personalizado para mejor debugging
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('🚀 [REQUEST] ${options.method} ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print(
            '✅ [RESPONSE] ${response.statusCode} ${response.requestOptions.uri}',
          );
          return handler.next(response);
        },
        onError: (error, handler) {
          print('❌ [ERROR] ${error.type} ${error.requestOptions.uri}');
          print('   Message: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  /// Obtener la URL base actual
  String get baseUrl => _config.apiBaseUrl;

  /// Método para verificar el estado del servidor
  Future<bool> health() async {
    try {
      final response = await dio.get('/health');
      return response.statusCode == 200;
    } catch (e) {
      print('Error en health check: $e');
      return false;
    }
  }

  /// Método para enviar mensaje al chatbot
  Future<Response> sendMessage(
    String message,
    List<Map<String, String>> history,
  ) async {
    try {
      print('📝 Enviando pregunta: $message');

      final response = await dio.post(
        '/ask',
        data: {'question': message, 'include_sources': true},
      );

      return response;
    } catch (e) {
      print('❌ Error al enviar mensaje: $e');
      rethrow;
    }
  }
}

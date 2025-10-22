import 'package:dio/dio.dart';

class ApiClient {
  late final Dio dio;

  // Configura la URL base según el dispositivo:
  // - Emulador Android: http://10.0.2.2:8000
  // - Dispositivo físico: http://IP_DE_TU_PC:8000
  // - Web/Desktop: http://localhost:8000
  static const String baseUrl = 'http://localhost:8000';

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Interceptor para logs (opcional)
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }

  // Método para verificar el estado del servidor
  Future<bool> health() async {
    try {
      final response = await dio.get('/health');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Método para enviar mensaje al chatbot
  Future<Response> sendMessage(
    String message,
    List<Map<String, String>> history,
  ) async {
    return await dio.post(
      '/ask',
      data: {'question': message, 'history': history},
    );
  }
}

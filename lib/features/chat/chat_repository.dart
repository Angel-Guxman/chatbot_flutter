import 'package:dio/dio.dart';
import '../../core/api_client.dart';
import '../../core/models.dart';

class ChatRepository {
  final ApiClient apiClient;

  ChatRepository(this.apiClient);

  /// Envía un mensaje al chatbot y devuelve la respuesta
  Future<String> ask(String message, List<Message> history) async {
    try {
      // Convertir historial al formato esperado por la API
      final historyJson = history.map((msg) => msg.toJson()).toList();

      // Realizar petición POST
      final response = await apiClient.sendMessage(message, historyJson);

      // Extraer la respuesta
      if (response.data != null && response.data['answer'] != null) {
        return response.data['answer'] as String;
      } else {
        throw Exception('Respuesta vacía del servidor');
      }
    } on DioException catch (e) {
      // Manejo de errores específicos de Dio
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Tiempo de espera agotado. Verifica tu conexión.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'No se puede conectar al servidor. Verifica que el backend esté ejecutándose en ${ApiClient.baseUrl}',
        );
      } else if (e.response?.statusCode == 500) {
        throw Exception('Error en el servidor. Intenta nuevamente.');
      } else {
        throw Exception('Error de red: ${e.message}');
      }
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }

  /// Verifica el estado del servidor
  Future<bool> checkHealth() async {
    return await apiClient.health();
  }
}

import 'package:flutter/material.dart';
import '../../core/models.dart';
import 'chat_repository.dart';

class ChatController extends ChangeNotifier {
  final ChatRepository repository;

  ChatController(this.repository);

  // Estado
  final List<Message> _messages = [];
  bool _loading = false;
  String? _error;

  // Getters
  List<Message> get messages => List.unmodifiable(_messages);
  bool get loading => _loading;
  String? get error => _error;
  bool get hasMessages => _messages.isNotEmpty;

  /// Envía un mensaje al chatbot
  Future<void> send(String text) async {
    if (text.trim().isEmpty) return;

    // Limpiar error previo
    _error = null;

    // Agregar mensaje del usuario
    final userMessage = Message(role: 'user', content: text.trim());
    _messages.add(userMessage);
    notifyListeners();

    // Activar indicador de carga
    _loading = true;
    notifyListeners();

    try {
      // Enviar mensaje a la API
      final answer = await repository.ask(text.trim(), _messages);

      // Agregar respuesta del asistente
      final assistantMessage = Message(role: 'assistant', content: answer);
      _messages.add(assistantMessage);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');

      // Agregar mensaje de error como respuesta del asistente
      final errorMessage = Message(
        role: 'assistant',
        content: 'Lo siento, ocurrió un error: $_error',
      );
      _messages.add(errorMessage);
    } finally {
      // Desactivar indicador de carga
      _loading = false;
      notifyListeners();
    }
  }

  /// Limpia el historial de mensajes
  void clearHistory() {
    _messages.clear();
    _error = null;
    notifyListeners();
  }

  /// Verifica la conexión con el servidor
  Future<bool> checkConnection() async {
    try {
      return await repository.checkHealth();
    } catch (e) {
      return false;
    }
  }
}

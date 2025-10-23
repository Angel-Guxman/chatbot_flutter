import 'package:flutter/material.dart';
import '../../core/models.dart';
import '../../core/storage_service.dart';
import 'chat_repository.dart';

class ChatController extends ChangeNotifier {
  final ChatRepository repository;
  final StorageService _storage = StorageService();

  ChatController(this.repository) {
    _loadMessages();
  }

  // Estado
  final List<Message> _messages = [];
  bool _loading = false;
  bool _isLoadingHistory = true;
  String? _error;

  // Getters
  List<Message> get messages => List.unmodifiable(_messages);
  bool get loading => _loading;
  bool get isLoadingHistory => _isLoadingHistory;
  String? get error => _error;
  bool get hasMessages => _messages.isNotEmpty;

  /// Cargar mensajes del almacenamiento local
  Future<void> _loadMessages() async {
    try {
      _isLoadingHistory = true;
      notifyListeners();

      final savedMessages = await _storage.loadMessages();
      _messages.addAll(savedMessages);

      _isLoadingHistory = false;
      notifyListeners();
    } catch (e) {
      print('Error al cargar historial: $e');
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  /// Guardar mensajes en el almacenamiento local
  Future<void> _saveMessages() async {
    try {
      await _storage.saveMessages(_messages);
    } catch (e) {
      print('Error al guardar mensajes: $e');
    }
  }

  /// Envía un mensaje al chatbot
  Future<void> send(String text) async {
    if (text.trim().isEmpty) return;

    // Limpiar error previo
    _error = null;

    // Agregar mensaje del usuario
    final userMessage = Message(role: 'user', content: text.trim());
    _messages.add(userMessage);
    notifyListeners();

    // Guardar en almacenamiento
    await _saveMessages();

    // Activar indicador de carga
    _loading = true;
    notifyListeners();

    try {
      print('🔄 Intentando conectar al backend...');
      print('📍 URL: ${repository.apiClient.dio.options.baseUrl}');

      // Enviar mensaje a la API
      final answer = await repository.ask(text.trim(), _messages);
      print('✅ Respuesta recibida del backend');

      // Agregar respuesta del asistente
      final assistantMessage = Message(role: 'assistant', content: answer);
      _messages.add(assistantMessage);

      // Guardar en almacenamiento
      await _saveMessages();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');

      // Agregar mensaje de error como respuesta del asistente
      final errorMessage = Message(
        role: 'assistant',
        content: 'Lo siento, ocurrió un error: $_error',
      );
      _messages.add(errorMessage);

      // Guardar en almacenamiento
      await _saveMessages();
    } finally {
      // Desactivar indicador de carga
      _loading = false;
      notifyListeners();
    }
  }

  /// Limpia el historial de mensajes
  Future<void> clearHistory() async {
    _messages.clear();
    _error = null;
    await _storage.clearMessages();
    notifyListeners();
  }

  /// Elimina un mensaje específico por índice
  Future<void> deleteMessage(int index) async {
    if (index >= 0 && index < _messages.length) {
      _messages.removeAt(index);
      await _saveMessages();
      notifyListeners();
    }
  }

  /// Exportar historial como texto
  String exportHistory() {
    final buffer = StringBuffer();
    buffer.writeln('Historial de Chat - Chatbot RAG');
    buffer.writeln('Exportado: ${DateTime.now()}');
    buffer.writeln('=' * 50);
    buffer.writeln();

    for (var message in _messages) {
      final role = message.isUser ? 'Usuario' : 'Asistente';
      buffer.writeln('[$role] - ${message.timestamp}');
      buffer.writeln(message.content);
      buffer.writeln('-' * 50);
      buffer.writeln();
    }

    return buffer.toString();
  }

  /// Obtener estadísticas del chat
  Map<String, dynamic> getStatistics() {
    final userMessages = _messages.where((m) => m.isUser).length;
    final assistantMessages = _messages.where((m) => m.isAssistant).length;

    return {
      'total': _messages.length,
      'user': userMessages,
      'assistant': assistantMessages,
      'firstMessage': _messages.isNotEmpty ? _messages.first.timestamp : null,
      'lastMessage': _messages.isNotEmpty ? _messages.last.timestamp : null,
    };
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

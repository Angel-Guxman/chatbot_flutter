import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class StorageService {
  static const String _messagesKey = 'chat_messages';
  static const String _themeKey = 'theme_mode';

  // Singleton
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  // Inicializar SharedPreferences
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ==================== MENSAJES ====================

  /// Guardar mensajes en almacenamiento local
  Future<bool> saveMessages(List<Message> messages) async {
    try {
      await init();
      final jsonList = messages
          .map(
            (msg) => {
              'role': msg.role,
              'content': msg.content,
              'timestamp': msg.timestamp.toIso8601String(),
            },
          )
          .toList();

      final jsonString = jsonEncode(jsonList);
      return await _prefs!.setString(_messagesKey, jsonString);
    } catch (e) {
      print('Error al guardar mensajes: $e');
      return false;
    }
  }

  /// Cargar mensajes desde almacenamiento local
  Future<List<Message>> loadMessages() async {
    try {
      await init();
      final jsonString = _prefs!.getString(_messagesKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map(
            (json) => Message(
              role: json['role'] as String,
              content: json['content'] as String,
              timestamp: DateTime.parse(json['timestamp'] as String),
            ),
          )
          .toList();
    } catch (e) {
      print('Error al cargar mensajes: $e');
      return [];
    }
  }

  /// Limpiar mensajes del almacenamiento
  Future<bool> clearMessages() async {
    try {
      await init();
      return await _prefs!.remove(_messagesKey);
    } catch (e) {
      print('Error al limpiar mensajes: $e');
      return false;
    }
  }

  // ==================== TEMA ====================

  /// Guardar preferencia de tema
  Future<bool> saveThemeMode(String themeMode) async {
    try {
      await init();
      return await _prefs!.setString(_themeKey, themeMode);
    } catch (e) {
      print('Error al guardar tema: $e');
      return false;
    }
  }

  /// Cargar preferencia de tema
  Future<String?> loadThemeMode() async {
    try {
      await init();
      return _prefs!.getString(_themeKey);
    } catch (e) {
      print('Error al cargar tema: $e');
      return null;
    }
  }

  // ==================== UTILIDADES ====================

  /// Obtener el tamaño aproximado de los datos almacenados (en bytes)
  Future<int> getStorageSize() async {
    try {
      await init();
      final messagesJson = _prefs!.getString(_messagesKey) ?? '';
      return messagesJson.length;
    } catch (e) {
      return 0;
    }
  }

  /// Limpiar todo el almacenamiento
  Future<bool> clearAll() async {
    try {
      await init();
      return await _prefs!.clear();
    } catch (e) {
      print('Error al limpiar almacenamiento: $e');
      return false;
    }
  }
}

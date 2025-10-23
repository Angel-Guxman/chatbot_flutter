import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuración centralizada de la aplicación
class AppConfig {
  // Singleton pattern
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  /// Inicializar la configuración
  static Future<void> initialize() async {
    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      print("erro al cargar el archivo");
      print(e);
    }
  }

  // ==================== API Configuration ====================

  /// URL base del backend
  String get apiBaseUrl {
    final url = dotenv.env['API_BASE_URL'];
    if (url == null || url.isEmpty) {
      throw Exception(
        'API_BASE_URL no está definida en el archivo .env\n'
        'Crea un archivo .env en la raíz del proyecto basado en .env.example',
      );
    }
    return url;
  }

  /// Timeout de conexión en segundos
  int get apiConnectTimeout {
    final timeout = dotenv.env['API_CONNECT_TIMEOUT'];
    return timeout != null ? int.tryParse(timeout) ?? 30 : 30;
  }

  /// Timeout de recepción en segundos
  int get apiReceiveTimeout {
    final timeout = dotenv.env['API_RECEIVE_TIMEOUT'];
    return timeout != null ? int.tryParse(timeout) ?? 30 : 30;
  }

  /// Habilitar logs de la API
  bool get apiEnableLogs {
    final logs = dotenv.env['API_ENABLE_LOGS'];
    return logs?.toLowerCase() == 'true';
  }

  // ==================== Helpers ====================

  /// Obtener tipo de entorno (para debugging)
  String get environmentType {
    if (apiBaseUrl.contains('10.0.2.2')) {
      return 'Android Emulator';
    } else if (apiBaseUrl.contains('localhost') ||
        apiBaseUrl.contains('127.0.0.1')) {
      return 'iOS Simulator / Desktop';
    } else {
      return 'Physical Device / Production';
    }
  }

  /// Imprimir configuración actual (útil para debugging)
  void printConfig() {
    print('=' * 50);
    print('📱 App Configuration');
    print('=' * 50);
    print('Environment: $environmentType');
    print('API Base URL: $apiBaseUrl');
    print('Connect Timeout: ${apiConnectTimeout}s');
    print('Receive Timeout: ${apiReceiveTimeout}s');
    print('Enable Logs: $apiEnableLogs');
    print('=' * 50);
  }
}

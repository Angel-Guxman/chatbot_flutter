import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/chat/chat_controller.dart';
import 'features/chat/chat_screen.dart';
import 'features/chat/chat_repository.dart';
import 'core/api_client.dart';
import 'core/theme_provider.dart';
import 'core/storage_service.dart';
import 'core/app_config.dart';

void main() async {
  // Asegurar que los bindings de Flutter estén inicializados
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Inicializar la configuración desde .env
    await AppConfig.initialize();

    // Imprimir configuración (útil para debugging)
    AppConfig().printConfig();

    // Inicializar el servicio de almacenamiento
    await StorageService().init();

    runApp(const MyApp());
  } catch (e) {
    print('❌ Error al inicializar la aplicación: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        Provider(create: (_) => ApiClient()),
        ProxyProvider<ApiClient, ChatRepository>(
          update: (_, client, __) => ChatRepository(client),
        ),
        ChangeNotifierProxyProvider<ChatRepository, ChatController>(
          create: (_) => ChatController(ChatRepository(ApiClient())),
          update: (_, repository, controller) =>
              controller ?? ChatController(repository),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Chatbot RAG',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.selectedThemeMode,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            home: const ChatScreen(),
          );
        },
      ),
    );
  }
}

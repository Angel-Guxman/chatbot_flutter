# 📱 Chatbot RAG - Frontend Flutter

Aplicación Flutter para interactuar con un chatbot RAG (Retrieve-Augment-Generate) implementado con FastAPI. Incluye persistencia local de mensajes y temas personalizables.

## 📋 Características

✅ **Interfaz de chat moderna y responsiva**
✅ **Persistencia local de mensajes** (se mantienen al cerrar la app)
✅ **Temas claro/oscuro/sistema** con preferencia guardada
✅ **Indicador de carga animado** ("Preparando respuesta...")
✅ **Historial exportable** en formato texto
✅ **Estadísticas del chat** (total de mensajes, fechas, etc.)
✅ **Manejo robusto de errores** de conexión
✅ **Scroll automático** al enviar/recibir mensajes

## 🚀 Requisitos Previos

- **Flutter SDK** (3.0.0 o superior)
- **Dart SDK** (3.0.0 o superior)
- **Backend FastAPI** ejecutándose en el puerto 8000

## 📦 Dependencias

```yaml
dependencies:
  flutter:
    sdk: flutter
  dio: ^5.7.0                      # Cliente HTTP



  # 🚀 Configuración del Proyecto

## 📋 Paso 1: Instalar Dependencias

```bash
flutter pub get
```

## 🔐 Paso 2: Configurar Variables de Entorno

### Opción A: Configuración Rápida (Emulador Android)

Copia el archivo de ejemplo y úsalo directamente:

```bash
# En la raíz del proyecto
cp .env.dev .env
```

### Opción B: Configuración Manual

Crea un archivo `.env` en la raíz del proyecto:

```bash
# Linux/Mac
touch .env

# Windows
type nul > .env
```

Edita el archivo `.env` con tu configuración:

```env
API_BASE_URL=http://10.0.2.2:8000
API_CONNECT_TIMEOUT=30
API_RECEIVE_TIMEOUT=30
API_ENABLE_LOGS=true
```

### 📱 URLs según el dispositivo:

| Dispositivo | URL |
|------------|-----|
| **Emulador Android** | `http://10.0.2.2:8000` |
| **Dispositivo Físico** | `http://TU_IP_LOCAL:8000` |
| **iOS Simulator** | `http://localhost:8000` |
| **Web/Desktop** | `http://localhost:8000` |

### 🔍 Cómo obtener tu IP local:

**Windows:**
```bash
ipconfig
# Busca "IPv4 Address" en WiFi
```

**Mac/Linux:**
```bash
ifconfig
# o
ip addr show
```

Ejemplo: Si tu IP es `192.168.1.50`, usa:
```env
API_BASE_URL=http://192.168.1.50:8000
```

## 🎯 Paso 3: Configuraciones por Entorno

El proyecto incluye archivos pre-configurados:

- **`.env.dev`** - Para emulador Android
- **`.env.device`** - Para dispositivo físico
- **`.env.prod`** - Para producción

Para cambiar de entorno, simplemente copia el archivo deseado:

```bash
# Usar configuración de emulador
cp .env.dev .env

# Usar configuración de dispositivo físico
cp .env.device .env

# Usar configuración de producción
cp .env.prod .env
```

## 🔧 Paso 4: Configurar el Backend

Asegúrate de que tu backend FastAPI esté corriendo:

```bash
# Debe usar --host 0.0.0.0 para aceptar conexiones externas
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

## ✅ Paso 5: Verificar Configuración

### 5.1 Verificar desde tu PC

Abre en tu navegador:
```
http://localhost:8000/health
```

Deberías ver:
```json
{
  "status": "healthy",
  "message": "API funcionando correctamente..."
}
```

### 5.2 Verificar desde el emulador

1. Abre Chrome en el emulador
2. Ve a: `http://10.0.2.2:8000/health`
3. Deberías ver el mismo JSON

### 5.3 Verificar la app Flutter

Al ejecutar la app, verás en la consola:

```
==================================================
📱 App Configuration
==================================================
Environment: Android Emulator
API Base URL: http://10.0.2.2:8000
Connect Timeout: 30s
Receive Timeout: 30s
Enable Logs: true
==================================================
```

## 🚀 Paso 6: Ejecutar la Aplicación

```bash
flutter run
```

## ⚠️ Troubleshooting

### Problema: "API_BASE_URL no está definida"

**Solución:** Asegúrate de tener un archivo `.env` en la raíz del proyecto.

```bash
# Verifica que existe
ls -la | grep .env

# Si no existe, créalo
cp .env.example .env
```

### Problema: "Connection refused"

**Soluciones:**

1. **Verifica que el backend esté corriendo:**
   ```bash
   uvicorn main:app --host 0.0.0.0 --port 8000
   ```

2. **Verifica el firewall (Windows):**
   ```powershell
   netsh advfirewall firewall add rule name="FastAPI" dir=in action=allow protocol=TCP localport=8000
   ```

3. **Verifica que uses la URL correcta:**
   - Emulador: `http://10.0.2.2:8000`
   - Dispositivo físico: Tu IP local

4. **Hot Restart (no solo Hot Reload):**
   Presiona `Shift + R` en la terminal de Flutter

### Problema: Dispositivo físico no conecta

**Soluciones:**

1. Tu celular y PC deben estar en la **misma red WiFi**
2. Usa tu IP local (no localhost)
3. Verifica el firewall

## 📝 Estructura de Archivos de Configuración

```
proyecto/
├── .env                 # Tu configuración actual (ignorado por git)
├── .env.example         # Plantilla de ejemplo
├── .env.dev            # Configuración de desarrollo
├── .env.device         # Configuración para dispositivo físico
├── .env.prod           # Configuración de producción
└── .gitignore          # .env está aquí (no se sube a git)
```

## 🔒 Seguridad

**IMPORTANTE:** El archivo `.env` está en `.gitignore` y **NO se debe subir a git**. 

Si trabajas en equipo:
1. Comparte `.env.example`
2. Cada desarrollador crea su propio `.env`
3. Nunca subas `.env` al repositorio

## 🎉 ¡Listo!

Tu aplicación ahora usa variables de entorno profesionalmente. Puedes cambiar fácilmente entre diferentes configuraciones sin modificar el código.
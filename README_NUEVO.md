# 🌱 UniAgro - Sistema de Monitoreo Hidropónico

> **Prototipo interactivo para invernadero hidropónico con arquitectura MVC y funcionalidades avanzadas de captura de imágenes**

## ✨ Características Principales

### 🏗️ Arquitectura Moderna (MVC)
- ✅ **Modelos**: Estructuras de datos tipadas y validadas
- ✅ **Controladores**: Lógica de negocio separada
- ✅ **Vistas**: Pantallas UI profesionales y responsivas
- ✅ **Provider**: Gestión de estado reactiva

### 📷 Sistema de Cámara Avanzado
- **Captura Manual**: Toma fotos bajo demanda
- **Captura Automática**: Fotografía cada 4 horas automáticamente
- **Monitoreo en Tiempo Real**: Transmisión en vivo desde la cámara
- **Historial**: Todas las imágenes se guardan con metadatos

### 📊 Telemetría Completa
- Temperatura ambiente y de suelo
- Humedad relativa y de suelo
- Concentración de CO₂
- Radiación solar
- Conductividad eléctrica
- pH de solución

### 🔗 Conectividad
- Bluetooth para sensores
- Wi-Fi para redes
- Escaneo QR para cámaras externas

### 🎨 Diseño Profesional
- Tema claro y oscuro
- Paleta de colores agrícola (verde)
- Gradientes y sombras elegantes
- Interfaz responsiva

---

## 🚀 Inicio Rápido

### Requisitos Previos
- Flutter 3.11+
- Dart 3.11+
- Android SDK 21+ o iOS 11+

### Instalación

```bash
# Clonar/navegar al proyecto
cd mi_prototipo

# Descargar dependencias
flutter pub get

# Ejecutar la aplicación
flutter run
```

---

## 📁 Estructura del Proyecto

```
lib/
├── main.dart                      # Entrada principal con configuración
├── models/                        # Modelos de datos
│   ├── user.dart
│   ├── sensor.dart
│   ├── telemetry_data.dart
│   ├── captured_image.dart
│   └── history_event.dart
├── controllers/                   # Lógica de negocio
│   ├── authentication_controller.dart
│   ├── sensor_controller.dart
│   ├── telemetry_controller.dart
│   ├── camera_controller.dart     ⭐ CÁMARA AVANZADA
│   └── robot_controller.dart
├── screens/                       # Interfaz de usuario
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── connectivity_screen.dart
│   ├── robot_control_screen.dart  ⭐ PANEL MEJORADO
│   ├── telemetry_screen.dart
│   └── history_gallery_screen.dart
└── widgets/                       # Componentes reutilizables
    ├── module_card.dart
    ├── telemetry_card.dart
    ├── status_header.dart
    └── sensor_tile.dart
```

---

## 🎯 Funcionalidades Clave

### 1. Sistema de Autenticación
```dart
// Login con validación
final success = await authController.login(email, password);

// Modo demo para pruebas
authController.loginAsDemo();
```

### 2. Gestión de Sensores
```dart
// Escanear dispositivos Bluetooth
await sensorController.scanDevices();

// Conectar/desconectar sensores
sensorController.toggleSensor(sensorId);
```

### 3. Captura Automática cada 4 Horas 🆕
```dart
// Iniciar monitoreo automático
await cameraController.startAutoCapture();

// Ver próxima captura programada
print(cameraController.nextAutoCaptureTime);

// Detener monitoreo
cameraController.stopAutoCapture();
```

### 4. Transmisión en Tiempo Real 🆕
```dart
// Activar streaming en vivo
await cameraController.enableLiveStream();

// Desactivar streaming
cameraController.disableLiveStream();
```

### 5. Telemetría
```dart
// Refrescar lecturas de sensores
await telemetryController.refreshData();

// Acceder a datos actuales
final temp = telemetryController.currentData.tempAmbient;
```

---

## 📱 Pantallas Principales

### Login
- Autenticación segura
- Validación de credenciales
- Modo demo para pruebas rápidas
- Diseño moderno con gradientes

### Dashboard
- Vista general del estado del sistema
- Acceso a 4 módulos principales
- Indicador de estado óptimo/alerta

### Control del Carrito ⭐
- **Captura Manual**: Botón para foto inmediata
- **Captura Automática**: 4 horas configurable
- **Tiempo Real**: Transmisión en vivo
- **Panel de Comandos**: Registro de comandos
- **Controles de Dirección**: 5 botones (arriba, abajo, izq, der, parar)

### Conectividad
- Escaneo de dispositivos Bluetooth
- Configuración Wi-Fi
- Vinculación QR

### Telemetría
- Gráficas de variables ambientales
- Gráficas de variables del suelo
- Indicadores de estado óptimo
- Estadísticas históricas

### Galería e Historial
- Visualización en grid de imágenes
- Timeline de eventos
- Información detallada por imagen
- Opciones de descarga y eliminación

---

## 🛠️ Configuración Técnica

### Dependencias Principales
```yaml
provider: ^6.1.2              # Gestión de estado
camera: ^0.10.5+5             # Captura de imágenes
image_picker: ^1.1.2          # Selector de imágenes
path_provider: ^2.1.3         # Rutas del sistema
permission_handler: ^11.4.4   # Permisos
uuid: ^4.0.0                  # IDs únicos
intl: ^0.19.0                 # Internacionalización
```

### Permisos Requeridos

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSCameraUsageDescription</key>
<string>Permiso para capturar muestras del carrito.</string>
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Permiso para emparejamiento de dispositivos.</string>
```

---

## 🔐 Credenciales de Prueba

```
Email: test@uniagro.com
Contraseña: 1234

O usa el botón "Modo Demo" para acceso inmediato
```

---

## 📊 Datos de Ejemplo

### Variables Ambientales Óptimas
- Temperatura: 18-28°C
- Humedad: 50-80%
- CO₂: 350-1000 ppm
- Radiación Solar: 300-1000 W/m²

### Variables del Suelo Óptimas
- Temperatura: 15-25°C
- Humedad: 30-70%
- pH: 5.5-7.5
- Conductividad: 0.5-2.5 dS/m

---

## 🎨 Paleta de Colores

| Elemento | Color | Hex |
|----------|-------|-----|
| Primario | Verde | #2E7D32 |
| Secundario | Azul | #1E88E5 |
| Terciario | Naranja | #F57C00 |
| Error | Rojo | #D32F2F |
| Éxito | Verde Claro | #43A047 |

---

## 📝 Notas Importantes

### Almacenamiento de Imágenes
- Las imágenes se guardan en `getApplicationDocumentsDirectory()`
- Ruta: `/data/data/com.example.mi_prototipo/app_documents/`

### Timer Automático
- Se cancela automáticamente al destruir el controlador
- Persiste mientras la app esté en memoria
- Se reinicia al cerrar y abrir la app

### Validación de Datos
- Todos los modelos incluyen validación
- Datos de telemetría se validan contra rangos óptimos

---

## 🚀 Mejoras Futuras

- [ ] Base de datos SQLite local
- [ ] Sincronización con la nube (Firebase)
- [ ] Geolocalización GPS
- [ ] Análisis de imágenes con IA
- [ ] Notificaciones push
- [ ] Reportes en PDF
- [ ] Integración con IoT real
- [ ] Modo offline
- [ ] Estadísticas avanzadas

---

## 📚 Documentación Adicional

- `REFACTORING_SUMMARY.md` - Detalles completos de la refactorización
- `GUIA_EJECUCION.md` - Guía paso a paso para ejecutar
- `analysis_options.yaml` - Reglas de análisis de código

---

## 🤝 Contribuciones

Este es un proyecto de prototipo educativo. Siéntete libre de:
- Hacer fork del código
- Proponer mejoras
- Reportar bugs
- Agregar nuevas funcionalidades

---

## 📄 Licencia

Proyecto educativo - Proyecto de Estadía 2026

---

## 👨‍💻 Autor

**Desarrollado por**: Sistema de Refactorización Automático
**Versión**: 1.0.0+1
**Última actualización**: Junio 4, 2026

---

## ❓ FAQ

### ¿Funciona la cámara en el emulador?
Parcialmente. El emulador android tiene limitaciones con la cámara. Para pruebas completas, usa un dispositivo físico.

### ¿Se pierden los datos al cerrar la app?
Sí, el prototipo actual no persiste datos. Para guardarlos, integra SQLite o Firebase.

### ¿Cuál es el intervalo de captura automática?
Por defecto es cada 4 horas, pero es configurable en `CameraController`.

### ¿Puedo cambiar los temas?
Sí, los temas están en `main.dart` - `_buildLightTheme()` y `_buildDarkTheme()`

---

**¡Gracias por usar UniAgro! 🌱**

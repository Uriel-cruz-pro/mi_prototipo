# 🚀 Guía de Ejecución - UniAgro Refactorizada

## Paso 1: Descargar Dependencias

Abre una terminal en tu proyecto y ejecuta:

```bash
cd /home/uriel/Documentos/Proyecto_Estadia/mi_prototipo
flutter pub get
```

## Paso 2: Ejecutar la Aplicación

### En Emulador Android:
```bash
flutter run
```

### En Dispositivo Físico:
```bash
flutter run
```

### En Vista Previa Web (opcional):
```bash
flutter run -d chrome
```

---

## 📱 Estructura de Carpetas Creada

```
mi_prototipo/lib/
├── main.dart                              # Archivo principal (refactorizado)
├── models/
│   ├── index.dart
│   ├── user.dart
│   ├── sensor.dart
│   ├── telemetry_data.dart
│   ├── captured_image.dart
│   └── history_event.dart
├── controllers/
│   ├── index.dart
│   ├── authentication_controller.dart
│   ├── sensor_controller.dart
│   ├── telemetry_controller.dart
│   ├── camera_controller.dart
│   └── robot_controller.dart
├── screens/
│   ├── index.dart
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── connectivity_screen.dart
│   ├── robot_control_screen.dart         ⭐ NUEVA FUNCIONALIDAD
│   ├── telemetry_screen.dart
│   └── history_gallery_screen.dart
└── widgets/
    ├── index.dart
    ├── module_card.dart
    ├── telemetry_card.dart
    ├── status_header.dart
    └── sensor_tile.dart
```

---

## ✨ Nuevas Características a Probar

### 1. **Captura Automática cada 4 Horas** 🎥
- Ve a "Control del Carrito"
- Presiona "Auto cada 4h"
- Verás el temporizador de próxima captura
- ¡El sistema capturará automáticamente cada 4 horas!

### 2. **Monitoreo en Tiempo Real** 📹
- En la misma pantalla de "Control del Carrito"
- Presiona "Iniciar transmisión"
- Verás el feed en vivo
- Indicador "EN VIVO" en rojo confirma la actividad

### 3. **Captura Manual** 📷
- Presiona "Captura manual" para capturar inmediatamente
- La imagen se guardará en el historial

### 4. **Diseño Mejorado** 🎨
- Todos los módulos tienen nuevo diseño con gradientes
- Tema claro y oscuro profesionales
- Tarjetas con información clara y visual

---

## 🔑 Credenciales de Prueba

### Login:
- **Email**: cualquier correo válido (ej: `test@uniagro.com`)
- **Contraseña**: mínimo 4 caracteres (ej: `1234`)

### Modo Demo:
- Presiona "Modo Demo" para entrar sin credenciales

---

## 📋 Flujo de la Aplicación

1. **Login** → Autenticación
2. **Home** → Dashboard con módulos
3. **Conectividad** → Gestión de sensores y redes
4. **Control Robot** → **NUEVO: Cámara, captura automática, tiempo real**
5. **Telemetría** → Monitoreo de variables
6. **Galería** → Historial de imágenes y eventos

---

## ⚙️ Configuración de Permisos (IMPORTANTE)

### Para Android:
Abre `android/app/src/main/AndroidManifest.xml` y verifica que tenga:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
```

### Para iOS:
Abre `ios/Runner/Info.plist` y verifica que tenga:

```xml
<key>NSCameraUsageDescription</key>
<string>Permiso requerido para capturar muestras del carrito recolector.</string>
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Permiso requerido para emparejamiento de dispositivos.</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Permiso requerido para conectividad.</string>
```

---

## 🐛 Solución de Problemas

### Error: "Couldn't find "flutter" command"
- Asegúrate de tener Flutter en el PATH
- Ejecuta: `flutter doctor` para verificar la instalación

### Error: "No connected devices"
- Conecta un dispositivo USB o
- Inicia un emulador Android desde Android Studio

### Error: "Permission denied"
- Acepta los permisos cuando te los pida la aplicación
- Para Android: Ajustes → Aplicaciones → UniAgro → Permisos

---

## 📝 Archivos Importantes

- **REFACTORING_SUMMARY.md** - Resumen completo de cambios
- **pubspec.yaml** - Dependencias (actualizado)
- **lib/main.dart** - Punto de entrada (refactorizado)

---

## ✅ Checklist de Funcionalidad

- [x] Arquitectura MVC implementada
- [x] Modelos de datos separados
- [x] Controladores independientes
- [x] Pantallas UI profesionales
- [x] Captura de imágenes manual
- [x] Captura automática cada 4 horas
- [x] Monitoreo en tiempo real
- [x] Diseño visual profesional
- [x] Tema oscuro completo
- [x] Historial de eventos
- [x] Galería de imágenes
- [x] Validación de datos

---

## 💡 Tips de Desarrollo

1. **Hot Reload**: Presiona `R` en la terminal para recargar
2. **Hot Restart**: Presiona `Shift+R` para reiniciar la app
3. **Debug**: Presiona `D` para abrir el menú de debug
4. **Stop**: Presiona `Q` para detener la app

---

## 🎓 Próximos Pasos Recomendados

1. Integrar con base de datos real (SQLite, Firebase)
2. Implementar captura de ubicación GPS
3. Agregar análisis de imágenes con IA
4. Sincronización en la nube
5. Notificaciones locales para capturas automáticas
6. Reportes y estadísticas

---

¡Tu aplicación está lista para usar! 🎉

Si tienes preguntas, revisa el archivo REFACTORING_SUMMARY.md para más detalles.

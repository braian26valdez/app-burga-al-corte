# 🍔 Burga al Corte - Aplicación Móvil Flutter

Aplicación móvil multiplataforma (Android/iOS) para el sistema POS de Burga al Corte, desarrollada con Flutter y Firebase Firestore.

## 📱 Características

✅ **Login con Roles**: Administrador, Cajero, Delivery  
✅ **Menú Burga**: Lista de productos desde Firebase con carrito  
✅ **Registro de Ventas**: Captura de datos del cliente (nombre, teléfono, dirección) y método de pago  
✅ **Recaudación**: Ver totales por método de pago (Efectivo, Mercado Pago, Transferencia) por día  
✅ **Historial de Cierres**: Cierres de caja diarios con desglose detallado  
✅ **Reportes de Ventas**: 4 sub-pestañas  
  - Por Período: Estadísticas entre fechas  
  - Por Producto: Productos más vendidos  
  - Por Usuario: Performance de cada vendedor  
  - Gráficos: Visualizaciones estadísticas  
✅ **Procesar Pedidos**: Guardar en Firebase Firestore  
✅ **Estados de Pedido**: Pendiente, Completado, Cancelado  
✅ **UI Material Design 3**: Interfaz moderna y fluida  
✅ **Sincronización en Tiempo Real**: Todos los cambios se reflejan instantáneamente  

## 🚀 Instalación de Flutter

### Windows

1. **Descargar Flutter SDK**:
   - Ve a https://docs.flutter.dev/get-started/install/windows
   - Descarga el Flutter SDK (última versión estable)
   - Extrae el zip en `C:\src\flutter`

2. **Agregar Flutter al PATH**:
   ```powershell
   # Ejecutar en PowerShell como Administrador
   [System.Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\src\flutter\bin", [System.EnvironmentVariableTarget]::Machine)
   ```

3. **Verificar instalación**:
   ```powershell
   flutter doctor
   ```

4. **Instalar dependencias**:
   - **Android Studio**: Para compilar APK (https://developer.android.com/studio)
   - **Git**: `winget install Git.Git`
   - **Visual Studio** (para Windows apps): https://visualstudio.microsoft.com/downloads/

### macOS (para generar IPA de iPhone)

1. **Instalar Flutter**:
   ```bash
   cd ~
   git clone https://github.com/flutter/flutter.git -b stable
   echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.zshrc
   source ~/.zshrc
   flutter doctor
   ```

2. **Instalar Xcode** (para iOS):
   - Descargar desde App Store
   - Abrir Xcode y aceptar licencia
   ```bash
   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
   sudo xcodebuild -runFirstLaunch
   ```

3. **Instalar CocoaPods**:
   ```bash
   sudo gem install cocoapods
   ```

## 🔧 Configuración del Proyecto

### 1. Configurar Firebase

Edita `lib/main.dart` y reemplaza las credenciales de Firebase con las tuyas:

```dart
await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: 'TU_API_KEY',
    appId: 'TU_APP_ID',
    messagingSenderId: 'TU_SENDER_ID',
    projectId: 'burgaalcorte',  // Tu proyecto
    storageBucket: 'burgaalcorte.appspot.com',
  ),
);
```

**Cómo obtener las credenciales:**

1. Ve a https://console.firebase.google.com
2. Selecciona tu proyecto "burgaalcorte"
3. Configuración del proyecto → Tus apps → Agrega una app (Android/iOS)
4. Descarga `google-services.json` (Android) o `GoogleService-Info.plist` (iOS)
5. Copia los valores de configuración al código

### 2. Instalar Dependencias

```powershell
cd flutter_mobile
flutter pub get
```

## 📦 Ejecutar en Desarrollo

### Emulador Android

```powershell
# Listar emuladores disponibles
flutter emulators

# Crear un emulador (si no existe)
flutter emulators --create

# Ejecutar la app
flutter run
```

### Dispositivo Android Físico

1. Habilita **Opciones de Desarrollador** en tu Android:
   - Configuración → Acerca del teléfono → Toca 7 veces en "Número de compilación"
   
2. Habilita **Depuración USB**:
   - Configuración → Opciones de desarrollador → Depuración USB

3. Conecta el teléfono por USB y ejecuta:
   ```powershell
   flutter devices  # Verifica que aparezca tu dispositivo
   flutter run
   ```

### iOS Simulator (solo macOS)

```bash
open -a Simulator
flutter run
```

## 📱 Generar APK para Android

### APK Normal (para compartir/instalar manualmente)

```powershell
# APK de prueba (debug)
flutter build apk --debug

# APK de producción (optimizado)
flutter build apk --release
```

El APK se genera en: `build/app/outputs/flutter-apk/app-release.apk`

### App Bundle (para Google Play Store)

```powershell
flutter build appbundle --release
```

El AAB se genera en: `build/app/outputs/bundle/release/app-release.aab`

## 🍎 Generar IPA para iPhone (solo macOS)

### 1. Configurar Certificados

1. Crea una cuenta de Apple Developer (https://developer.apple.com)
2. En Xcode, ve a Preferences → Accounts → Agrega tu Apple ID
3. Abre el proyecto iOS:
   ```bash
   open ios/Runner.xcworkspace
   ```
4. En Xcode, selecciona "Runner" → Signing & Capabilities
5. Selecciona tu Team y Bundle Identifier único

### 2. Generar IPA

```bash
# Para desarrollo (instalar directamente en iPhone conectado)
flutter build ios --debug

# Para producción (App Store)
flutter build ios --release
```

## 📋 Credenciales de Prueba

| Usuario   | Contraseña   | Rol            |
|-----------|--------------|----------------|
| admin     | admin123     | Administrador  |
| cajero    | cajero123    | Cajero         |
| delivery  | delivery123  | Delivery       |

## 🗂️ Estructura del Proyecto

```
flutter_mobile/
├── lib/
│   ├── main.dart                         # Entrada de la app
│   ├── models/
│   │   ├── product.dart                 # Modelo de productos
│   │   └── order.dart                   # Modelo de pedidos
│   ├── screens/
│   │   ├── login_screen.dart            # Pantalla de login
│   │   ├── menu_screen.dart             # Navegación principal (5 pestañas)
│   │   ├── cart_screen.dart             # Carrito de compras
│   │   ├── registro_ventas_screen.dart  # Registro con datos de cliente
│   │   ├── recaudacion_screen.dart      # Recaudación por método de pago
│   │   ├── cierres_screen.dart          # Historial de cierres
│   │   ├── reportes_screen.dart         # Reportes (4 sub-pestañas)
│   │   └── sales_screen.dart            # Ventas del día
│   └── services/
│       ├── firebase_service.dart        # Servicio de Firebase
│       └── cart_provider.dart           # Estado del carrito
├── pubspec.yaml                          # Dependencias
└── README.md                             # Esta documentación
```

## 🔥 Integración con Firebase

La app se conecta a las mismas colecciones de Firebase que la versión desktop:

- **productos**: Lista de productos disponibles
- **pedidos**: Pedidos realizados con detalles
- **cierres**: Cierres de caja (si se implementa)

## 🆘 Solución de Problemas

### Error: "firebase_core not found"

```powershell
flutter clean
flutter pub get
flutter run
```

### Error: "SDK location not found"

Crea `android/local.properties`:
```properties
sdk.dir=C:\\Users\\TU_USUARIO\\AppData\\Local\\Android\\Sdk
```

### Error de compilación en iOS

```bash
cd ios
pod install
cd ..
flutter clean
flutter run
```

### App muy lenta en debug

Es normal. La versión `--release` es mucho más rápida:
```powershell
flutter run --release
```

## 📊 Comparación con Otras Opciones

| Característica       | Flutter | Kivy  | BeeWare | React Native |
|---------------------|---------|-------|---------|--------------|
| Python 3.14         | ❌      | ❌    | ❌      | ❌           |
| Funciona HOY        | ✅      | ❌    | ❌      | ✅           |
| UI Nativa           | ✅      | ❌    | ✅      | ✅           |
| Performance         | ⭐⭐⭐⭐⭐ | ⭐⭐⭐  | ⭐⭐⭐⭐  | ⭐⭐⭐⭐     |
| Tamaño APK          | ~15MB   | ~40MB | ~15MB   | ~25MB        |
| Comunidad           | Enorme  | Media | Pequeña | Enorme       |
| Documentación       | ⭐⭐⭐⭐⭐ | ⭐⭐⭐  | ⭐⭐⭐   | ⭐⭐⭐⭐⭐    |
| Firebase SDK        | Oficial | Manual| Manual  | Oficial      |

**Flutter es la mejor opción** si no puedes usar Python 3.12.

## 📞 Comandos Útiles

```powershell
# Ver dispositivos conectados
flutter devices

# Limpiar caché de compilación
flutter clean

# Actualizar dependencias
flutter pub upgrade

# Ver logs en tiempo real
flutter logs

# Analizar rendimiento
flutter analyze

# Ejecutar tests
flutter test

# Ver versión de Flutter
flutter --version

# Verificar configuración
flutter doctor -v
```

## 🎯 Próximos Pasos

1. **Personalizar colores**: Edita `lib/main.dart` en `ThemeData`
2. **Agregar logo**: Coloca imágenes en `assets/` y actualiza `pubspec.yaml`
3. **Notificaciones push**: Agrega Firebase Cloud Messaging
4. **Modo offline**: Implementa caché local con SQLite
5. **Autenticación Firebase**: Reemplazar login hardcoded por Firebase Auth

## 📄 Licencia

Proyecto privado - Burga al Corte © 2025

---

**¿Necesitas ayuda?** Revisa la documentación oficial de Flutter: https://docs.flutter.dev

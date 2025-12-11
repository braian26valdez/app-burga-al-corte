# 🚀 Guía Rápida: Instalar en tu Celular

## Opción 1: APK Directo (Android) - MÁS FÁCIL ✅

### Paso 1: Instalar Flutter
```powershell
# Descargar Flutter desde: https://docs.flutter.dev/get-started/install/windows
# Extraer en C:\src\flutter
# Agregar al PATH: C:\src\flutter\bin
```

### Paso 2: Verificar
```powershell
flutter doctor
```

### Paso 3: Instalar Android Studio
- Descargar desde: https://developer.android.com/studio
- Instalar Android SDK

### Paso 4: Configurar Firebase
Edita `lib/main.dart` línea 10-17 con tus credenciales de Firebase

### Paso 5: Generar APK
```powershell
cd "c:\Users\braia\Desktop\para convertir\flutter_mobile"
flutter pub get
flutter build apk --release
```

### Paso 6: Instalar en tu celular
1. El APK está en: `build/app/outputs/flutter-apk/app-release.apk`
2. Copia el APK a tu celular (USB, Bluetooth, Drive)
3. En el celular: habilita "Orígenes desconocidos" en Configuración
4. Abre el APK y presiona "Instalar"
5. ¡Listo! 🎉

## Opción 2: iPhone (iOS) - Requiere Mac 🍎

### Requisitos:
- MacBook o iMac
- Xcode instalado
- Cuenta de Apple Developer ($99/año)

### Pasos:
```bash
# 1. Instalar Flutter en Mac
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# 2. Instalar dependencias
flutter doctor

# 3. Generar IPA
cd flutter_mobile
flutter build ios --release

# 4. Usar Xcode para firmar y subir a App Store
open ios/Runner.xcworkspace
```

## ⏱️ Tiempo Estimado

| Paso                      | Tiempo       |
|---------------------------|--------------|
| Instalar Flutter          | 10-15 min    |
| Instalar Android Studio   | 20-30 min    |
| Configurar Firebase       | 5 min        |
| Generar APK               | 5-10 min     |
| **TOTAL**                 | **40-60 min**|

## ❓ ¿Problemas?

### "flutter: no se reconoce como comando"
- Verifica que agregaste `C:\src\flutter\bin` al PATH
- Reinicia PowerShell

### "Android SDK not found"
- Instala Android Studio
- Abre Android Studio → SDK Manager → Instala Android SDK

### "Firebase error"
- Verifica que copiaste correctamente las credenciales
- Asegúrate de que el proyecto Firebase existe

## 📱 Alternativa: Solo Probar (Sin Instalar)

Si solo quieres **ver cómo funciona sin instalarlo en tu celular**, usa un emulador:

```powershell
# Crear emulador Android
flutter emulators --create

# Ejecutar app en el emulador
flutter run
```

Esto abre un celular virtual en tu PC para probar la app.

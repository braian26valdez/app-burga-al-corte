// File generated from serviceAccountKey.json
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBxxxxxxxxxxxxxxxxxxxxxxxxxxx',
    appId: '1:104645847059854639466:web:xxxx',
    messagingSenderId: '104645847059854639466',
    projectId: 'la-burga-al-corte',
    authDomain: 'la-burga-al-corte.firebaseapp.com',
    storageBucket: 'la-burga-al-corte.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDy1Yr36NaEcp2IPbPM28pMjx9iv1y3mmw',
    appId: '1:297665758581:android:1f8e5faa8fb90275503f3c',
    messagingSenderId: '297665758581',
    projectId: 'la-burga-al-corte',
    storageBucket: 'la-burga-al-corte.firebasestorage.app',
  );

  // Base de datos de respaldo
  static const FirebaseOptions androidRespaldo = FirebaseOptions(
    apiKey: 'AIzaSyB4lHXPoufr8iJpmksCN2PSWAfWFFlrhtE',
    appId: '1:292399285192:android:c04c7be2d9fd875d9436fd',
    messagingSenderId: '292399285192',
    projectId: 'burga-al-cortee',
    storageBucket: 'burga-al-cortee.firebasestorage.app',
  );

  // Obtener opciones según el tipo de base de datos
  static FirebaseOptions getOptions(bool usePrincipal) {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return usePrincipal ? android : androidRespaldo;
      case TargetPlatform.iOS:
        return ios;
      default:
        return usePrincipal ? android : androidRespaldo;
    }
  }

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx',
    appId: '1:104645847059854639466:ios:xxxxxxxxxxxxxxxx',
    messagingSenderId: '104645847059854639466',
    projectId: 'la-burga-al-corte',
    storageBucket: 'la-burga-al-corte.appspot.com',
    iosClientId: '104645847059854639466-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.apps.googleusercontent.com',
    iosBundleId: 'com.burgaalcorte.flutterMobile',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx',
    appId: '1:104645847059854639466:ios:xxxxxxxxxxxxxxxx',
    messagingSenderId: '104645847059854639466',
    projectId: 'la-burga-al-corte',
    storageBucket: 'la-burga-al-corte.appspot.com',
    iosClientId: '104645847059854639466-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.apps.googleusercontent.com',
    iosBundleId: 'com.burgaalcorte.flutterMobile',
  );
}

// Configuración para base de datos de RESPALDO
class BackupFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAqYiJxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx',
    appId: '1:xxxxxxxxxxxxxxx:android:xxxxxxxxxxxxxxxx',
    messagingSenderId: 'xxxxxxxxxxxxxxx',
    projectId: 'burga-al-cortee',
    storageBucket: 'burga-al-cortee.appspot.com',
  );
}

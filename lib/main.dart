import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'services/cart_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar ambas apps Firebase (Principal y Respaldo)
  try {
    // Firebase Principal
    await Firebase.initializeApp(
      name: 'principal',
      options: const FirebaseOptions(
        apiKey: 'AIzaSyDy1Yr36NaEcp2IPbPM28pMjx9iv1y3mmw',
        appId: '1:297665758581:android:1f8e5faa8fb90275503f3c',
        messagingSenderId: '297665758581',
        projectId: 'la-burga-al-corte',
        storageBucket: 'la-burga-al-corte.firebasestorage.app',
      ),
    );
    
    // Firebase Respaldo
    await Firebase.initializeApp(
      name: 'respaldo',
      options: const FirebaseOptions(
        apiKey: 'AIzaSyB4lHXPoufr8iJpmksCN2PSWAfWFFlrhtE',
        appId: '1:292399285192:android:c04c7be2d9fd875d9436fd',
        messagingSenderId: '292399285192',
        projectId: 'burga-al-cortee',
        storageBucket: 'burga-al-cortee.firebasestorage.app',
      ),
    );
  } catch (e) {
    debugPrint('Error inicializando Firebase: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: MaterialApp(
        title: 'Burga al Corte',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFF6B35),  // Naranja Burga
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 2,
          ),
        ),
        home: const LoginScreen(),
      ),
    );
  }
}

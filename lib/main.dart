import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'splash_screen.dart'; // Pastikan import ke file splash_screen anda
import 'firebase_options.dart';
import 'screens/firebase_test_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase dengan options yang berbeda per platform
  if (kIsWeb) {
    // Untuk web: gunakan firebase_options.dart
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } else {
    // Untuk Android/iOS/Windows: google-services.json sudah cukup
    await Firebase.initializeApp();
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Library',
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blue,
      ),
      // Aplikasi dimulai dari halaman SplashScreen
      home: const SplashScreen(),
      routes: {
        '/firebase-test': (context) => const FirebaseTestPage(),
      },
    );
  }
}
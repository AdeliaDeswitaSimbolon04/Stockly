import 'package:flutter/material.dart';
import 'splash_screen.dart';   // sudah terhubung
import 'login.dart';
import 'register.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Halaman pertama
      home: const SplashScreen(),

      // Routing supaya bisa dipanggil dengan Navigator.pushNamed
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
      },
    );
  }
}

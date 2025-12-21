import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'login.dart';
import 'register.dart';
import 'beranda.dart';
import 'tambah_barang_page.dart';
import 'profile_page.dart';
import 'analysis_page.dart';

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
        '/beranda': (context) => const BerandaPage(),
        '/inventory': (context) => const TambahBarangPage(),
        '/profile': (context) => const ProfilePage(),
        '/analysis': (context) => const AnalysisPage(),
      },
    );
  }
}

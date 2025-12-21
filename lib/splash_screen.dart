import 'package:flutter/material.dart';
import 'login.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> fadeLogo;
  late Animation<double> scaleLogo;
  late Animation<Offset> slideLogo;

  late Animation<double> fadeText;
  late Animation<Offset> slideText;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // -----------------------
    // ANIMASI LOGO
    // -----------------------
    fadeLogo = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.0, 0.5)),
    );

    scaleLogo = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    slideLogo = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.0, 0.6)),
    );

    // -----------------------
    // ANIMASI TEKS
    // -----------------------
    fadeText = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.5, 1.0)),
    );

    slideText = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.5, 1.0)),
    );

    controller.forward();

    // AUTO REDIRECT
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(seconds: 3),
          pageBuilder: (_, animation, __) => const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // ============================
        // GRADIENT BACKGROUND BARU
        // ============================
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6A6A8F), // ungu muda
              Color(0xFFDE7BAF), // pink gradasi bawah
            ],
          ),
        ),
        child: Stack(
          children: [
            // Dekorasi lingkaran
            Positioned(top: 120, left: 40, child: circle(70)),
            Positioned(top: 80, right: 40, child: circle(18)),
            Positioned(bottom: 200, right: 20, child: circle(90)),
            Positioned(bottom: 80, left: 50, child: circle(40)),

            // Konten utama
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // LOGO + ANIMASI
                  FadeTransition(
                    opacity: fadeLogo,
                    child: SlideTransition(
                      position: slideLogo,
                      child: ScaleTransition(
                        scale: scaleLogo,
                        child: SizedBox(
                          width: 135,
                          height: 135,
                          child: Image.asset(
                            "lib/assets/logo.png",
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // TEKS STOCKLY
                  FadeTransition(
                    opacity: fadeText,
                    child: SlideTransition(
                      position: slideText,
                      child: const Text(
                        "Stockly",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================
  // LINGKARAN DEKORASI (WARNA BARU)
  // ============================
  Widget circle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFFFC9DA), // pink pastel lembut
        shape: BoxShape.circle,
      ),
    );
  }
}

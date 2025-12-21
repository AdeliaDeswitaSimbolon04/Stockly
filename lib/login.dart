import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'database_helper.dart';
import 'api_service.dart';
import 'register.dart';
import 'user_session.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _login() async {
    String email = _emailController.text;
    String password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar("Email dan Password harus diisi!");
      return;
    }

    try {
      // Use ApiService instead of DatabaseHelper
      var result = await ApiService.loginUser(email, password);

      if (result['status'] == 'success') {
        var user = result['data'];
        
        // Simpan sesi user
        UserSession.instance.login(user);

        _showSnackBar("Login Berhasil! Selamat datang ${user['name']}");
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/beranda');
        }
      } else {
        _showSnackBar("Login Gagal! ${result['message']}");
      }
    } catch (e) {
      // debugPrint("Login exception: $e"); // Use debugPrint if needed
      _showSnackBar("Terjadi kesalahan sistem: $e");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            width: double.infinity,
            height: double.infinity,

            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF6A6A8F),
                  Color(0xFFDE7BAF),
                ],
                begin: Alignment.topCenter,
                end: Alignment.center,
              ),
            ),

            child: SafeArea(
              child: Column(
                children: [
                   // ✨ BAGIAN ATAS (STACK DENGAN GAMBAR MENIMPA BOX)
                  SizedBox(
                    height: constraints.maxHeight * 0.32,
                    width: double.infinity,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // TEKS HELLO
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 15),

                              Text(
                                "Hello!",
                                style: GoogleFonts.roboto(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                "Selamat datang di Stockly",
                                style: GoogleFonts.seaweedScript(
                                  fontSize: 26,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ⭐ GAMBAR KARTU STOK DI KANAN & MENIMPA BOX ABU-ABU
                        Positioned(
                          right: 5,
                          bottom: -50,
                          child: SizedBox(
                            height: constraints.maxHeight * 0.22, // Reduced from 0.30 to make text visible
                            child: Image.asset(
                              "lib/assets/KartuStok.png",
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40), // agar tidak tertimpa gambar

                  // ✨ BAGIAN BAWAH
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD2D3D5),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(35),
                          topRight: Radius.circular(35),
                        ),
                      ),

                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topCenter,

                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 25),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // EMAIL INPUT
                              Container(
                                width: constraints.maxWidth * 0.85,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 15, vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey),
                                  color: Colors.white,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.email_outlined,
                                        color: Colors.grey),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextField(
                                        controller: _emailController,
                                        decoration: InputDecoration(
                                          hintText: "email",
                                          border: InputBorder.none,
                                          hintStyle: GoogleFonts.roboto(),
                                        ),
                                        style: GoogleFonts.roboto(),
                                      ),
                                    )
                                  ],
                                ),
                              ),

                              const SizedBox(height: 18),

                              // PASSWORD INPUT
                              Container(
                                width: constraints.maxWidth * 0.85,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 15, vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey),
                                  color: Colors.white,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.lock_outline,
                                        color: Colors.grey),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextField(
                                        controller: _passwordController,
                                        obscureText: true,
                                        decoration: InputDecoration(
                                          hintText: "kata sandi",
                                          border: InputBorder.none,
                                          hintStyle: GoogleFonts.roboto(),
                                        ),
                                        style: GoogleFonts.roboto(),
                                      ),
                                    )
                                  ],
                                ),
                              ),

                              const SizedBox(height: 25),

                              // BUTTON MASUK
                              SizedBox(
                                width: constraints.maxWidth * 0.85,
                                height: 48,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF7676A8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _login,
                                  child: Text(
                                    "M A S U K",
                                    style: GoogleFonts.roboto(
                                      letterSpacing: 3,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Divider
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                      width: constraints.maxWidth * 0.30,
                                      child: const Divider()),
                                  Text("  Atau Lanjutkan dengan  ",
                                      style: GoogleFonts.roboto(fontSize: 12)),
                                  SizedBox(
                                      width: constraints.maxWidth * 0.30,
                                      child: const Divider()),
                                ],
                              ),

                              const SizedBox(height: 20),

                              // Social Icons
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset("lib/assets/google.png", height: 30),
                                  const SizedBox(width: 20),
                                  Image.asset("lib/assets/facebook.png", height: 30),
                                  const SizedBox(width: 20),
                                  Image.asset("lib/assets/apple.png", height: 30),
                                  const SizedBox(width: 20),
                                  Image.asset("lib/assets/twitter.png", height: 30),
                                ],
                              ),

                              const SizedBox(height: 18),

                              // Daftar
                              Row(
                                children: [
                                  Text("Belum punya akun? ",
                                      style: GoogleFonts.roboto(fontSize: 13)),

                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const RegisterScreen(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      "Daftar",
                                      style: GoogleFonts.roboto(
                                        color: Colors.blue,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

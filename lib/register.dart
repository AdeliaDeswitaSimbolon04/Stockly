import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'database_helper.dart';
import 'api_service.dart';
import 'login.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  void _register() async {
    String email = _emailController.text;
    String name = _nameController.text;
    String phone = _phoneController.text;
    String code = _idController.text;
    String password = _passwordController.text;
    String confirmPassword = _confirmPasswordController.text;

    if (email.isEmpty || name.isEmpty || phone.isEmpty || code.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showSnackBar("Semua kolom harus diisi!");
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar("Password konfirmasi tidak cocok!");
      return;
    }

    Map<String, dynamic> user = {
      'email': email,
      'name': name,
      'password': password,
      'phone': phone,
      'user_code': code,
    };

    try {
      var result = await ApiService.registerUser(user);

      if (result['status'] == 'success') {
        _showSnackBar("Registrasi Berhasil! Silakan Login.");
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      } else {
        _showSnackBar("Gagal Mendaftar! ${result['message']}");
      }
    } catch (e) {
      print("Register exception: $e");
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
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6A6A8F),
              Color(0xFFDE7BAF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 30),

              // ====== TITLE ======
              Text(
                "Buat Akun",
                style: GoogleFonts.roboto(
                  fontSize: 43,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 40),

              // === FORM FIELD CONTAINER ===
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: [
                      _buildInputField(
                        controller: _emailController,
                        icon: Icons.email_outlined,
                        hint: "Masukkan email",
                      ),
                      const SizedBox(height: 15),

                      _buildInputField(
                        controller: _nameController,
                        icon: Icons.person_outline,
                        hint: "Masukkan nama",
                      ),
                      const SizedBox(height: 15),

                      _buildInputField(
                        controller: _phoneController,
                        icon: Icons.phone_android,
                        hint: "Masukkan No. Telepon",
                      ),
                      const SizedBox(height: 15),

                      _buildInputField(
                        controller: _idController,
                        icon: Icons.badge_outlined,
                        hint: "Masukkan ID / Kode User",
                      ),
                      const SizedBox(height: 15),

                      _buildInputField(
                        controller: _passwordController,
                        icon: Icons.lock_outline,
                        hint: "Buat password",
                        obscure: true,
                      ),
                      const SizedBox(height: 15),

                      _buildInputField(
                        controller: _confirmPasswordController,
                        icon: Icons.lock_outline,
                        hint: "Konfirmasi password",
                        obscure: true,
                      ),
                      const SizedBox(height: 30),

                      // ===== BUTTON =====
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6F6FAF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _register,
                          child: const Text(
                            "D A F T A R",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ====== LOGIN LINK ======
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Sudah punya akun? ",
                            style: TextStyle(color: Colors.white),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const LoginScreen()),
                              );
                            },
                            child: const Text(
                              "Masuk",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          )
                        ],
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // REUSABLE INPUT FIELD
  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool obscure = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.grey),
          hintText: hint,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        ),
      ),
    );
  }
}

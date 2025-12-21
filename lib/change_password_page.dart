import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'database_helper.dart';
import 'api_service.dart';
import 'user_session.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController _oldPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  void _savePassword() async {
    final user = UserSession.instance.currentUser;
    if (user == null) return;
    
    String oldPass = _oldPassController.text;
    String newPass = _newPassController.text;
    String confirmPass = _confirmPassController.text;

    if (oldPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      _showSnackBar("Semua kolom harus diisi");
      return;
    }
    
    // Verify old password (simple match with session data)
    // Note: In real app, verify with DB or Hash. Here session has the password (plain text as per current impl).
    if (user['password'] != oldPass) {
      _showSnackBar("Kata sandi lama salah!");
      return;
    }

    if (newPass != confirmPass) {
       _showSnackBar("Konfirmasi kata sandi tidak cocok!");
       return;
    }

    try {
      // await DatabaseHelper().changePassword(user['email'], newPass);
      var res = await ApiService.changePassword(user['email'], newPass);
      
      if (res['status'] == 'success') {
        // Update Session
        Map<String, dynamic> newSession = Map.from(user);
        newSession['password'] = newPass;
        UserSession.instance.login(newSession);
  
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Kata sandi berhasil diubah!")),
          );
          Navigator.pop(context);
        }
      } else {
         if (mounted) {
          _showSnackBar("Gagal mengubah kata sandi: ${res['message']}");
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar("Gagal mengubah kata sandi: $e");
      }
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Ganti Kata Sandi", style: GoogleFonts.roboto(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
               _buildTextField("Kata Sandi Lama", _oldPassController, true),
               const SizedBox(height: 20),
               _buildTextField("Kata Sandi Baru", _newPassController, true),
               const SizedBox(height: 20),
               _buildTextField("Konfirmasi Kata Sandi Baru", _confirmPassController, true),
               const SizedBox(height: 40),

               SizedBox(
                 width: double.infinity,
                 height: 50,
                 child: ElevatedButton(
                   style: ElevatedButton.styleFrom(
                     backgroundColor: const Color(0xFF78769E),
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                   ),
                   onPressed: _savePassword,
                   child: Text("SIMPAN", style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: Colors.white)),
                 ),
               ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, bool obscure) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          ),
        ),
      ],
    );
  }
}

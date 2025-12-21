import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'database_helper.dart';
import 'api_service.dart';
import 'user_session.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _idController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = UserSession.instance.currentUser;
    if (user != null) {
      _nameController.text = user['name'] ?? '';
      _emailController.text = user['email'] ?? '';
      _phoneController.text = user['phone'] ?? '';
      _idController.text = user['user_code'] ?? '';
    }
  }

  void _saveProfile() async {
    final user = UserSession.instance.currentUser;
    if (user == null) return;

    Map<String, dynamic> updatedUser = {
      'id': user['id'],
      'name': _nameController.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'user_code': _idController.text, 
      // Password tetap sama, tidak diikutkan di sini karena kolom password not null.
      // Wait, update method just updates fields provided? No, my updateUser takes map.
      // `db.update` updates only columns present in map? Yes usually.
    };
    
    // Tapi password required in DB schema? No, update query only updates keys present.
    // However, if I pass a map with keys, sqflite updates those.
    // I should NOT overwrite password with null.
    
    try {
      // await DatabaseHelper().updateUser(updatedUser);
      var res = await ApiService.updateProfile(updatedUser);
      
      if (res['status'] == 'success') {
        // Update Session (merge with old data to keep password)
        Map<String, dynamic> newSession = Map.from(user);
        newSession['name'] = updatedUser['name'];
        newSession['email'] = updatedUser['email'];
        newSession['phone'] = updatedUser['phone'];
        newSession['user_code'] = updatedUser['user_code'];
        
        UserSession.instance.login(newSession);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profil berhasil diperbarui!")),
          );
          Navigator.pop(context);
        }
      } else {
         if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Gagal: ${res['message']}")),
          );
        }       
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memperbarui: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Edit Profil", style: GoogleFonts.roboto(color: Colors.black)),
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
               _buildTextField("Nama Lengkap", _nameController, Icons.person),
               const SizedBox(height: 20),
               _buildTextField("Email", _emailController, Icons.email),
               const SizedBox(height: 20),
               _buildTextField("No. Telepon", _phoneController, Icons.phone),
               const SizedBox(height: 20),
               _buildTextField("ID / Kode User", _idController, Icons.badge),
               const SizedBox(height: 40),

               SizedBox(
                 width: double.infinity,
                 height: 50,
                 child: ElevatedButton(
                   style: ElevatedButton.styleFrom(
                     backgroundColor: const Color(0xFF78769E),
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                   ),
                   onPressed: _saveProfile,
                   child: Text("SIMPAN", style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: Colors.white)),
                 ),
               ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          ),
        ),
      ],
    );
  }
}

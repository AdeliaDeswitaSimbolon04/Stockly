import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProfilePage(),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // Warna utama (Primary Color)
  static const Color primary = Color(0xFF78769E);

  // ---------------- DATA PROFIL LENGKAP DALAM BAHASA INDONESIA ----------------
  static const String profileName = "Ingrid Theresia";
  static const String profileJob = "Manajer Gudang"; // Diterjemahkan
  static const String profileEmail = "ingridtheresia@gmail.com";
  static const String profilePhone = "+62 812-6789-3456";
  static const String profileId = "ID_Akun: INV-2024-001";
  static const String profileLocation = "Gudang A, Jakarta"; // Diterjemahkan

  // ---------------- FUNGSI POPUP DIALOG KELUAR ----------------
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.0),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: _buildFancyLogoutDialog(context),
        );
      },
    );
  }

  Widget _buildFancyLogoutDialog(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Ikon Peringatan Besar
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.redAccent,
            size: 60,
          ),
          const SizedBox(height: 15),

          // Judul
          const Text(
            "Yakin Ingin Keluar?",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
          const SizedBox(height: 10),

          // Deskripsi
          const Text(
            "Anda akan dialihkan ke halaman login. Pastikan semua perubahan sudah disimpan.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 25),

          // Tombol Aksi
          Row(
            children: <Widget>[
              // Tombol Batal
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    foregroundColor: primary,
                    side: const BorderSide(color: primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text("Batal",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 15),

              // Tombol Keluar (Aksi Utama)
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 3,
                  ),
                  onPressed: () {
                    print("Pengguna berhasil keluar (Logout) - Aksi utama");
                    Navigator.of(context).pop();
                    // Lakukan navigasi ke halaman login di sini
                  },
                  child: const Text("Keluar",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // ---------------- AKHIR FUNGSI POPUP DIALOG ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD1B0AC),
      body: SafeArea(
        // SingleChildScrollView memungkinkan seluruh konten di-scroll
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ---------------- HEADER ----------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: const BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(30),
                  ),
                ),
                child: const Center(
                  child: Text(
                    "Profil",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ---------------- CARD FOTO & NAMA ----------------
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 35,
                      // MEMANGGIL FOTO DARI ASSET
                      backgroundImage: AssetImage("assets/Inggrid.jpg"),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      profileName,
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDDCEC),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        profileJob,
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ---------------- INFORMASI AKUN ----------------
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("informasi akun",
                        style: TextStyle(fontSize: 14)),
                    const SizedBox(height: 10),
                    InfoItem(icon: Icons.email, text: profileEmail),
                    InfoItem(icon: Icons.phone, text: profilePhone),
                    InfoItem(icon: Icons.badge, text: profileId),
                    InfoItem(icon: Icons.location_on, text: profileLocation),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ---------------- MENU LIST ----------------
              const _MenuSection(),

              const SizedBox(height: 20),

              // ---------------- BUTTON KELUAR ----------------
              // Meneruskan fungsi dialog ke tombol
              _LogoutButton(onPressed: () => _showLogoutDialog(context)),

              const SizedBox(height: 30),

              // --------------- BOTTOM NAV ----------------
              const _BottomBar(),
            ],
          ),
        ),
      ),
    );
  }
}

// =================================================================
// WIDGET PEMBANTU
// =================================================================

class InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const InfoItem({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 10),
          Text(text),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: const [
          MenuItem(icon: Icons.settings, title: "Edit Profile"),
          MenuItem(icon: Icons.lock, title: "Ganti Kata Sandi"),
          MenuItem(icon: Icons.notifications, title: "Notifikasi"),
          MenuItem(icon: Icons.language, title: "Bahasa"),
        ],
      ),
    );
  }
}

class MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const MenuItem({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 26),
      title: Text(title),
      onTap: () {
        // Logika ketika menu diklik
      },
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _LogoutButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 30),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.logout),
        label: const Text("Keluar"),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF78769E),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          BottomIcon(icon: Icons.home, text: "Beranda"),
          BottomIcon(icon: Icons.add_circle, text: "Tambah"),
          BottomIcon(icon: Icons.list, text: "Aktivitas"),
          BottomIcon(icon: Icons.person, text: "Profil", active: true),
        ],
      ),
    );
  }
}

class BottomIcon extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool active;

  const BottomIcon({
    super.key,
    required this.icon,
    required this.text,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: active ? Colors.white : Colors.white70),
        const SizedBox(height: 4),
        Text(
          text,
          style: TextStyle(
              fontSize: 12, color: active ? Colors.white : Colors.white70),
        ),
      ],
    );
  }
}

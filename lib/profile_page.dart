import 'package:flutter/material.dart';
import 'page_transitions.dart';
import 'beranda.dart';
import 'tambah_barang_page.dart';
import 'analysis_page.dart';
import 'user_session.dart';
import 'edit_profile_page.dart';
import 'change_password_page.dart';
import 'add_new_product_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Warna utama (Primary Color)
  static const Color primary = Color(0xFF78769E);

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
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.redAccent,
            size: 60,
          ),
          const SizedBox(height: 15),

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

          const Text(
            "Anda akan dialihkan ke halaman login. Pastikan semua perubahan sudah disimpan.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 25),

          Row(
            children: <Widget>[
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
                    UserSession.instance.logout();
                    Navigator.of(context).pop();
                    Navigator.pushReplacementNamed(context, '/login');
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

  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = UserSession.instance.currentUser;
    final String displayName = user != null ? (user['name'] ?? "Tamu") : "Tamu";
    final String displayEmail = user != null ? (user['email'] ?? "-") : "-";
    final String displayJob = user != null ? "Staff Gudang" : "Tamu"; 
    final String displayPhone = user != null ? (user['phone'] ?? "-") : "-";
    final String displayCode = user != null ? (user['user_code'] ?? "-") : "-";

    return Scaffold(
      backgroundColor: const Color(0xFFD1B0AC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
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
                      backgroundImage: AssetImage("lib/assets/Inggrid.jpg"), 
                    ),
                    const SizedBox(height: 12),
                    Text(
                      displayName,
                      style:
                          const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDDCEC),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        displayJob,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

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
                    InfoItem(icon: Icons.email, text: displayEmail),
                    InfoItem(icon: Icons.phone_android, text: displayPhone),
                    InfoItem(icon: Icons.badge, text: displayCode),
                    const InfoItem(icon: Icons.location_on, text: "Jakarta"),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Menu Section passed with refresh callback logic
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Column(
                    children: [
                      MenuItem(
                        icon: Icons.settings, 
                        title: "Edit Profile",
                        onTap: () async {
                           await Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage()));
                           _refresh(); // Rebuild after returning
                        },
                      ),
                      const Divider(height: 1, indent: 20, endIndent: 20),
                      MenuItem(
                        icon: Icons.lock, 
                        title: "Ganti Kata Sandi",
                        onTap: () async {
                           await Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordPage()));
                           _refresh();
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              _LogoutButton(onPressed: () => _showLogoutDialog(context)),

              const SizedBox(height: 30),

            ],
          ),
        ),
      ),
      bottomNavigationBar: const _BottomBar(),
    );
  }
}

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

class MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const MenuItem({super.key, required this.icon, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? () {
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text("Menu '$title' diklik")),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          child: Row(
            children: [
              Icon(icon, size: 26, color: Colors.black54),
              const SizedBox(width: 15),
              Text(
                title, 
                style: const TextStyle(fontWeight: FontWeight.w500)
              ),
              const Spacer(),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _LogoutButton({required this.onPressed});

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
          elevation: 2,
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.logout),
        label: const Text("Keluar"),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  // Warna yang sama dengan tambah_barang_page
  static const Color purple = Color(0xFF72749A);
  static const Color pink = Color(0xFFF593AD);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: purple,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                FadePageRoute(page: const BerandaPage()),
              );
            },
            child: _navItem(icon: Icons.home, label: "Beranda", active: false),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                FadePageRoute(page: const TambahBarangPage()),
              );
            },
            child: _navItem(
              icon: Icons.inventory_2,
              label: "Stok",
              active: false,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                FadePageRoute(page: const AddNewProductPage()),
              );
            },
            child: _navItem(
              icon: Icons.add_box,
              label: "Produk",
              active: false,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                FadePageRoute(page: const AnalysisPage()),
              );
            },
            child: _navItem(icon: Icons.bar_chart, label: "Analisis", active: false),
          ),
          GestureDetector(
            onTap: () {},
            child: _navItem(icon: Icons.person, label: "Profil", active: true),
          ),
        ],
      ),
    );
  }

  // Nav item widget yang sama dengan tambah_barang_page
  Widget _navItem({
    required IconData icon,
    required String label,
    required bool active,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 28, color: active ? Colors.white : pink),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : pink,
            fontSize: 12,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

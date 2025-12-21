import 'package:flutter/material.dart';
import 'api_service.dart';

/**
 * Halaman Notifikasi
 * Menampilkan daftar peringatan stok menipis dan produk yang mendekati/sudah kadaluarsa.
 */
class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  // Palet warna yang digunakan sesuai desain aplikasi
  final Color purple = const Color(0xFF6C6B94);
  final Color bgPink = const Color(0xFFF593AD);
  
  List<dynamic> _notifications = []; // Menyimpan daftar notifikasi dari API
  bool _isLoading = true;          // Status loading saat mengambil data

  @override
  void initState() {
    super.initState();
    _loadNotifications(); // Jalankan pengambilan data saat halaman dibuka
  }

  /**
   * Fungsi untuk mengambil data notifikasi dari Backend
   */
  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getNotifications();
    setState(() {
      _notifications = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgPink,
      appBar: AppBar(
        title: const Text("Notifikasi Stok & Expiry", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: purple,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      // RefreshIndicator memungkinkan user melakukan "Pull to Refresh"
      body: RefreshIndicator(
        onRefresh: _loadNotifications,
        color: purple,
        child: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _notifications.isEmpty
            ? _emptyState() // Tampilan jika tidak ada notifikasi
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _notifications.length,
                itemBuilder: (context, index) {
                  final notif = _notifications[index];
                  return _notificationCard(notif); // Membangun kartu untuk tiap item
                },
              ),
      ),
    );
  }

  /**
   * Widget untuk tampilan kosong (saat tidak ada notifikasi)
   */
  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: Colors.white.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text(
            "Tidak ada notifikasi",
            style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const Text(
            "Semua stok dan masa berlaku aman.",
            style: TextStyle(color: Colors.white70),
          ),
          // Memastikan ListView bisa di-scroll meskipun kosong (untuk pull to refresh)
          const Expanded(child: SizedBox()), 
        ],
      ),
    );
  }

  /**
   * Widget untuk membangun kartu notifikasi
   */
  Widget _notificationCard(Map<String, dynamic> notif) {
    Color statusColor;
    IconData iconData;
    
    // 1. Tentukan warna berdasarkan tingkat bahaya (Danger = Merah, Peringatan = Oranye)
    if (notif['type'] == 'danger') {
      statusColor = Colors.redAccent;
    } else {
      statusColor = Colors.orangeAccent;
    }

    // 2. Tentukan ikon berdasarkan kategori notifikasi
    if (notif['category'] == 'expiry') {
      iconData = Icons.event_busy; // Ikon kadaluarsa
    } else {
      iconData = Icons.inventory_2; // Ikon stok
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        decoration: BoxDecoration(
          // Memberikan sentuhan garis warna di kiri kartu sesuai status
          border: Border(left: BorderSide(color: statusColor, width: 6)),
          borderRadius: BorderRadius.circular(15),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: CircleAvatar(
            backgroundColor: statusColor.withOpacity(0.1),
            child: Icon(iconData, color: statusColor),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  notif['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF47385B)),
                ),
              ),
              // Menampilkan sisa hari jika informasi tersebut tersedia (khusus kadaluarsa)
              if (notif['category'] == 'expiry' && notif['days_left'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "${notif['days_left']} hari",
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              notif['message'],
              style: TextStyle(color: Colors.grey[800], fontSize: 13),
            ),
          ),
          isThreeLine: true,
        ),
      ),
    );
  }
}

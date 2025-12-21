import 'package:flutter/material.dart';
import 'dart:convert';
import 'item.dart';
import 'tambah_barang_page.dart';
import 'analysis_page.dart';
import 'profile_page.dart';
import 'add_new_product_page.dart';
// import 'database_helper.dart';
import 'api_service.dart';
import 'page_transitions.dart';
import 'notification_page.dart';
import 'add_stock_page.dart';
import 'stock_audit_page.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  // 🎨 WARNA KONSISTEN DENGAN APLIKASI
  final Color pink = const Color(0xFFF593AD);
  final Color purple = const Color(0xFF72749A);

  // 📂 KATEGORI FILTER
  String selectedCategory = "Semua";

  //  PENCARIAN
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = "";

  //  DATA PRODUK DARI DATABASE
  List<Item> _items = [];
  bool _isLoading = true;

  int _notifCount = 0;

  @override
  void initState() {
    super.initState();
    _loadItems();
    _loadNotifCount();
  }

  /**
   * Mengambil jumlah notifikasi dari API untuk ditampilkan sebagai badge di ikon lonceng.
   */
  void _loadNotifCount() async {
    final notifs = await ApiService.getNotifications();
    if (mounted) {
      setState(() {
        _notifCount = notifs.length;
      });
      
      // Jika ada notifikasi, cek apakah ada yang bersifat URGENT (kadaluarsa)
      _checkUrgentNotifications(notifs);
    }
  }

  /**
   * Filter notifikasi khusus kategori 'expiry' (Sudah/Hampir Kadaluarsa).
   */
  void _checkUrgentNotifications(List<dynamic> notifs) {
    // Mencari notifikasi yang memiliki kategori 'expiry'
    List<dynamic> expiryAlerts = notifs.where((n) => n['category'] == 'expiry').toList();
    
    if (expiryAlerts.isNotEmpty && mounted) {
      // Menunda eksekusi dialog agar tidak bentrok dengan proses render awal UI
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showExpiryWarningDialog(expiryAlerts);
      });
    }
  }

  /**
   * Menampilkan dialog Pop-up peringatan jika ditemukan barang yang kadaluarsa.
   */
  void _showExpiryWarningDialog(List<dynamic> alerts) {
    showDialog(
      context: context,
      barrierDismissible: false, // User harus menekan tombol untuk menutup
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            const SizedBox(width: 10),
            const Text("Peringatan Expiry", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Sistem mendeteksi produk dengan masa berlaku kritis:"),
            const SizedBox(height: 12),
            // Menampilkan maksimal 3 poin notifikasi agar dialog tidak terlalu panjang
            ...alerts.take(3).map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("• ", style: TextStyle(fontWeight: FontWeight.bold)),
                  Expanded(child: Text(a['message'], style: const TextStyle(fontSize: 13))),
                ],
              ),
            )),
            // Jika lebih dari 3, tampilkan keterangan jumlah sisanya
            if (alerts.length > 3)
              Text("...dan ${alerts.length - 3} lainnya", 
                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C6B94),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              // Pindah ke halaman notifikasi untuk melihat semuanya
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationPage()),
              );
            },
            child: const Text("Lihat Detail", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /**
   * Mengambil seluruh daftar produk dari database melalui API Service.
   */
  void _loadItems() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getItems(); 
    if (mounted) {
      setState(() {
        // Konversi data Map dari API menjadi List of Object 'Item'
        _items = data.map((e) => Item.fromMap(e)).toList();
        _isLoading = false;
      });
    }
  }

  // Filter produk berdasarkan kategori DAN pencarian
  List<Item> get filteredProducts {
    List<Item> products = _items;

    // Filter berdasarkan kategori
    if (selectedCategory != "Semua") {
      products = products.where((item) {
        return item.category == selectedCategory;
      }).toList();
    }

    // Filter berdasarkan pencarian
    if (searchQuery.isNotEmpty) {
      products = products.where((item) {
        final nameLower = item.name.toLowerCase();
        final codeLower = item.code.toLowerCase();
        final queryLower = searchQuery.toLowerCase();
        return nameLower.contains(queryLower) || codeLower.contains(queryLower);
      }).toList();
    }

    return products;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatPrice(double price) {
    // Format harga dengan pemisah ribuan dan 2 desimal
    String priceStr = price.toStringAsFixed(2);
    List<String> parts = priceStr.split('.');
    String intPart = parts[0];
    String decPart = parts[1];
    
    // Tambahkan pemisah ribuan
    String formatted = '';
    int count = 0;
    for (int i = intPart.length - 1; i >= 0; i--) {
      if (count == 3) {
        formatted = '.$formatted';
        count = 0;
      }
      formatted = intPart[i] + formatted;
      count++;
    }
    
    return 'Rp $formatted,$decPart';
  }

  void _confirmDelete(Item item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Hapus Produk"),
          content: Text("Apakah Anda yakin ingin menghapus \"${item.name}\"?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.pop(context);
                _deleteProduct(item);
              },
              child: const Text("Hapus", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _deleteProduct(Item item) async {
    try {
      var res = await ApiService.deleteItem(item.id!);
      
      if (mounted) {
        if (res['status'] == 'success') {
          // Tunggu sebentar untuk memastikan transaksi database selesai
          await Future.delayed(const Duration(milliseconds: 300));
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Produk berhasil dihapus!")),
          );
          _loadItems(); // Refresh list secara aman
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Gagal menghapus: ${res['message']}")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pink,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Beranda",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications, color: Colors.white, size: 28),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const NotificationPage()),
                          );
                          _loadNotifCount(); // Refresh count after returning
                        },
                      ),
                      if (_notifCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '$_notifCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // SEARCH BAR - FITUR BARU
            _searchBar(),

            const SizedBox(height: 12),

            // FILTER KATEGORI
            _categoryBar(),

            const SizedBox(height: 12),

            // LIST PRODUK
            Expanded(child: _productList()),
          ],
        ),
      ),


      // BOTTOM NAVIGATION
      bottomNavigationBar: Container(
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
              onTap: () {},
              child: _navItem(icon: Icons.home, label: "Beranda", active: true),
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
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  FadePageRoute(page: const AddNewProductPage()),
                );
                if (result == true) _loadItems();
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
              onTap: () {
                Navigator.push(
                  context,
                  FadePageRoute(page: const ProfilePage()),
                );
              },
              child: _navItem(icon: Icons.person, label: "Profil", active: false),
            ),
          ],
        ),
      ),
    );
  }

  // 🔍 SEARCH BAR - FITUR BARU
  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: "Cari produk...",
            hintStyle: TextStyle(color: Colors.grey[400]),
            prefixIcon: Icon(Icons.search, color: purple),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear, color: purple),
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                        searchQuery = "";
                      });
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  // ⭐ CATEGORY BAR
  Widget _categoryBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          _categoryButton("Semua", selectedCategory == "Semua"),
          _categoryButton("Makanan & Minuman", selectedCategory == "Makanan & Minuman"),
          _categoryButton("Kosmetik", selectedCategory == "Kosmetik"),
          _categoryButton("Obat-Obatan", selectedCategory == "Obat-Obatan"),
          _categoryButton("Toiletries", selectedCategory == "Toiletries"),
        ],
      ),
    );
  }

  // ⭐ TOMBOL KATEGORI
  Widget _categoryButton(String text, bool active) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = text;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? purple : Colors.white,
          ),
        ),
      ),
    );
  }

  // 📦 LIST PRODUK - TAMPILAN BARU (BERBEDA DARI STOK BARANG)
  Widget _productList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (filteredProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              searchQuery.isNotEmpty ? Icons.search_off : Icons.inventory_2_outlined,
              size: 80,
              color: Colors.white.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              searchQuery.isNotEmpty ? "Produk tidak ditemukan" : "Tidak ada produk",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
            if (searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  "Coba kata kunci lain",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.70, // Decreased (made taller) to prevent overflow
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: filteredProducts.length,
      itemBuilder: (context, index) {
        final item = filteredProducts[index];
        final category = item.category;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // GAMBAR PRODUK dengan TOMBOL HAPUS
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  children: [
                    Container(
                      height: 105,
                      width: double.infinity,
                      color: Colors.grey[100],
                      child: _buildItemImage(item.image),
                    ),
                    // Tombol Hapus
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _confirmDelete(item),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // INFO PRODUK
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10), // Reduced from 12
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // NAMA PRODUK
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13, // Reduced from 14
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2), // Reduced to prevent overflow

                      // KATEGORI
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 10, // Reduced from 11
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const Spacer(),

                      // HARGA
                      Text(
                        _formatPrice(item.hargaJual),
                        style: TextStyle(
                          fontSize: 14, // Reduced from 15
                          fontWeight: FontWeight.bold,
                          color: purple,
                        ),
                      ),
                      const SizedBox(height: 4), // Reduced to prevent overflow

                      // STOK BADGE & KELOLA BUTTON
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: (item.stok <= 30) ? Colors.redAccent.withOpacity(0.8) : purple.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    (item.stok <= 30) ? Icons.warning_amber_rounded : Icons.inventory_2,
                                    size: 10,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      "Stok: ${item.stok}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Button: Audit (New professional page)
                          GestureDetector(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => StockAuditPage(item: item)),
                              );
                              if (result == true) _loadItems();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF47385B),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(Icons.analytics_outlined, color: Colors.white, size: 16),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 🔘 NAV ITEM BOTTOM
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

  Widget _buildItemImage(String imageStr) {
    if (imageStr.startsWith('data:image')) {
      return _safeBase64Image(imageStr);
    } else {
      return Image.asset(
        imageStr,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Center(child: Icon(Icons.image_not_supported, color: Colors.grey));
        },
      );
    }
  }

  Widget _safeBase64Image(String source) {
    try {
      String base64Str = source.split(',').last.trim();
      while (base64Str.length % 4 != 0) {
        base64Str += '=';
      }
      return Image.memory(
        base64Decode(base64Str),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
      );
    } catch (e) {
      return const Icon(Icons.broken_image);
    }
  }
}

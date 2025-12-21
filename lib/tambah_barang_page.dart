import 'package:flutter/material.dart';
import 'dart:convert';
import 'item.dart';
import 'api_service.dart';
import 'add_stock_page.dart';
import 'page_transitions.dart';
import 'beranda.dart';
import 'profile_page.dart';
import 'analysis_page.dart';
import 'notification_page.dart';
import 'add_new_product_page.dart';

class TambahBarangPage extends StatefulWidget {
  const TambahBarangPage({super.key});

  @override
  State<TambahBarangPage> createState() => _TambahBarangPageState();
}

class _TambahBarangPageState extends State<TambahBarangPage> {
  // 🎨 WARNA FIGMA
  final Color pink = const Color(0xFFF593AD);
  final Color purple = const Color(0xFF72749A);

  // 📂 KATEGORI AKTIF
  String selectedCategory = "Makanan & Minuman";

  //  PENCARIAN
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = "";

  List<Item> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getItems(
      category: selectedCategory,
      search: searchQuery.isEmpty ? null : searchQuery,
    );
    setState(() {
      _items = data.map((e) => Item.fromMap(e)).toList();
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pink,

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   const Text(
                    "Stok Barang",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications, color: Colors.white, size: 28),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationPage()),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),
            _searchBar(),

            const SizedBox(height: 12),
            _categoryBar(),

            const SizedBox(height: 12),
            Expanded(child: _itemList()),
          ],
        ),
      ),

      // ⭐ BOTTOM NAVIGATION FIX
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
              onTap: () {
                Navigator.push(
                  context,
                  FadePageRoute(page: const BerandaPage()),
                );
              },
              child: _navItem(icon: Icons.home, label: "Beranda", active: false),
            ),
            GestureDetector(
              onTap: () {},
              child: _navItem(
                icon: Icons.inventory_2,
                label: "Stok",
                active: true,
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

  // 🔍 SEARCH BAR
  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
          _loadItems(); // Fetch DB
        },
        decoration: InputDecoration(
          hintText: "Cari barang...",
          prefixIcon: const Icon(Icons.search),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      searchQuery = "";
                    });
                    _loadItems(); // Fetch DB
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          contentPadding: const EdgeInsets.symmetric(vertical: 6),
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
        _loadItems(); // Fetch DB
      },
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? purple : const Color(0xFF72749A),
          ),
        ),
      ),
    );
  }

  // 📦 LIST ITEM
  Widget _itemList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Tampilkan pesan jika tidak ada hasil
    if (_items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off,
                size: 80, color: Colors.white.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              "Tidak ada barang ditemukan",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              searchQuery.isNotEmpty
                  ? "Coba kata kunci lain"
                  : "Belum ada barang di kategori ini",
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              _buildItemImage(item.image),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(child: Text("Masuk: ${item.masuk}", style: const TextStyle(fontSize: 12))),
                        Flexible(child: Text("Keluar: ${item.keluar}", style: const TextStyle(fontSize: 12))),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(child: Text("Stok: ${item.stok}", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                        Flexible(child: Text("Rp ${item.hargaJual.toStringAsFixed(0)}", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: purple))),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              GestureDetector(
                onTap: () async {
                  final updated = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AddStockPage(item: item)),
                  );
                  if (updated == true) _loadItems(); // Refresh data
                },
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    border: Border.all(color: purple),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.add, color: purple),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildItemImage(String imageStr) {
    if (imageStr.startsWith('data:image')) {
      return Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _safeBase64Image(imageStr),
        ),
      );
    } else {
      return Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            imageStr,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, color: Colors.grey),
          ),
        ),
      );
    }
  }

  Widget _safeBase64Image(String source) {
    try {
      String base64Str = source.split(',').last.trim();
      // Fix padding if necessary
      while (base64Str.length % 4 != 0) {
        base64Str += '=';
      }
      return Image.memory(
        base64Decode(base64Str),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 30),
      );
    } catch (e) {
      return const Icon(Icons.broken_image, size: 30);
    }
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
}

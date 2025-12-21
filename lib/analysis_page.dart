import 'package:flutter/material.dart';
import 'page_transitions.dart';
import 'beranda.dart';
import 'tambah_barang_page.dart';
import 'profile_page.dart';
import 'dart:math' as math;
import 'api_service.dart';
import 'item.dart';
import 'add_new_product_page.dart';

class AnalysisPage extends StatefulWidget {
  const AnalysisPage({super.key});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  // Warna yang sama dengan tambah_barang_page dan profile_page
  static const Color purple = Color(0xFF72749A);
  static const Color pink = Color(0xFFF593AD);

  int totalMasuk = 0;
  int totalKeluar = 0;

  // Data Chart
  int stockKonsumsi = 0;
  int stockRumahTangga = 0;
  int stockObat = 0;
  int stockKecantikan = 0;
  
  String latestDate = "-";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final data = await ApiService.getItems();
    int tMasuk = 0;
    int tKeluar = 0;
    
    int cKonsumsi = 0;
    int cRumahTangga = 0;
    int cObat = 0;
    int cKecantikan = 0;
    
    DateTime? maxDate;

    for (var row in data) {
      final item = Item.fromMap(row);
      tMasuk += item.masuk;
      tKeluar += item.keluar;

      // Kategori mapping - Safety check for null stok
      int itemStock = item.stok > 0 ? item.stok : 0; // Avoid negative stock summation errors
      
      if (item.category == 'Makanan & Minuman') {
        cKonsumsi += itemStock;
      } else if (item.category == 'Toiletries') {
        cRumahTangga += item.stok;
      } else if (item.category == 'Obat-Obatan') {
        cObat += item.stok;
      } else if (item.category == 'Kosmetik') {
        cKecantikan += item.stok;
      }
      
      // Find latest date from last_updated (MySQL TIMESTAMP)
      if (item.lastUpdated != null && item.lastUpdated!.isNotEmpty) {
        try {
          DateTime? d;
          if (item.lastUpdated!.contains('-')) {
             // Handle "YYYY-MM-DD HH:MM:SS"
             d = DateTime.parse(item.lastUpdated!);
          } else if (item.lastUpdated!.contains('/')) {
             // Handle "DD/MM/YYYY" as fallback
             List<String> parts = item.lastUpdated!.split('/');
             if (parts.length == 3) {
               d = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
             }
          }
          
          if (d != null) {
            if (maxDate == null || d.isAfter(maxDate)) {
              maxDate = d;
            }
          }
        } catch (e) {
          // ignore parse error
        }
      }
    }

    if (mounted) {
      setState(() {
        totalMasuk = tMasuk;
        totalKeluar = tKeluar;
        stockKonsumsi = cKonsumsi >= 0 ? cKonsumsi : 0;
        stockRumahTangga = cRumahTangga >= 0 ? cRumahTangga : 0;
        stockObat = cObat >= 0 ? cObat : 0;
        stockKecantikan = cKecantikan >= 0 ? cKecantikan : 0;
        
        if (maxDate != null) {
          latestDate = "${maxDate.day.toString().padLeft(2, '0')}/${maxDate.month.toString().padLeft(2, '0')}/${maxDate.year}";
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: purple,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              width: width,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    "Analisis Stok",
                    style: TextStyle(
                      fontSize: 28,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Pantau pergerakan stok\nmasuk & keluar secara\nreal-time",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _mainCard(context),
                  const SizedBox(height: 80), // Space for bottom nav
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const _BottomBar(),
    );
  }

  Widget _mainCard(BuildContext context) {
    // Dynamic scaling logic
    int maxStock = [stockKonsumsi, stockRumahTangga, stockObat, stockKecantikan].reduce(math.max);
    if (maxStock == 0) maxStock = 100; // Default max if all 0
    
    // Y-Axis labels
    int y1 = (maxStock / 3).round();
    int y2 = (maxStock * 2 / 3).round();
    int y3 = maxStock;

    double scale(int value) {
      if (value == 0) return 4;
      // Scale relative to maxStock, max height 140
      double h = (value / maxStock) * 140;
      return h;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Pergerakan Stok",
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),

          /// === BAR CHART WITH AXES ===
          SizedBox(
            height: 240,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Y-Axis
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$y3', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                    Text('$y2', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                    Text('$y1', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                    const Text('0', style: TextStyle(color: Colors.grey, fontSize: 10)),
                  ],
                ),
                const SizedBox(width: 10),
                // Chart Bars with Labels
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _barWithLabel(
                          height: scale(stockKonsumsi),
                          label: 'Makanan &\nMinuman',
                          color: const Color(0xFFF48FB1),
                          value: stockKonsumsi,
                        ),
                        const SizedBox(width: 8),
                        _barWithLabel(
                          height: scale(stockRumahTangga),
                          label: 'Toiletries',
                          color: const Color(0xFFD81B60),
                          value: stockRumahTangga,
                        ),
                        const SizedBox(width: 8),
                        _barWithLabel(
                          height: scale(stockObat),
                          label: 'Obat-\nobatan',
                          color: const Color(0xFF6A1B9A),
                          value: stockObat,
                        ),
                        const SizedBox(width: 8),
                        _barWithLabel(
                          height: scale(stockKecantikan),
                          label: 'Kosmetik',
                          color: const Color(0xFF9FA8DA),
                          value: stockKecantikan,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          /// === DONUT + KET ===
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: CircularProgressIndicator(
                        value: (totalMasuk + totalKeluar) == 0 ? 0 : totalMasuk / (totalMasuk + totalKeluar),
                        strokeWidth: 20,
                        backgroundColor: const Color(0xFF9FA8DA),
                        valueColor:
                            const AlwaysStoppedAnimation(Color(0xFFF48FB1)),
                      ),
                    ),
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                    )
                  ],
                ),
              ),
              const SizedBox(width: 30),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text(
                    "Pergerakan\nstok dalam 1\nbulan terakhir",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Terakhir Update:\n$latestDate",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF48FB1), // Pink color highlight
                    ),
                  ),
                ],
              ),
            )
          ],
        ),

          const SizedBox(height: 30),

          /// TITLE
          const Text(
            "Total Keseluruhan",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),

          /// === TWO CARD ROW ===
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _totalCard(
                icon: Icons.arrow_upward_rounded,
                label: "Total Barang Masuk",
                value: "$totalMasuk",
                iconColor: purple,
                iconBgColor: purple,
              ),
              _totalCard(
                icon: Icons.arrow_downward_rounded,
                label: "Total Barang Keluar",
                value: "$totalKeluar",
                iconColor: const Color(0xFFF48FB1),
                iconBgColor: const Color(0xFFF48FB1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _barWithLabel({required double height, required String label, required Color color, int? value}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (value != null)
           Text("$value", style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 4),
        Container(
          width: 28,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 70, // Sedikit lebih lebar untuk memuat icon + teks
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black87,
                    height: 1.1,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _legend(Color color, String text) {
    return SizedBox(
      width: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, height: 1.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalCard({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color iconBgColor,
  }) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: iconBgColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 12, height: 1.2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          )
        ],
      ),
    );
  }
}

// Bottom Navigation Bar - sama dengan inventory dan profile
class _BottomBar extends StatelessWidget {
  const _BottomBar();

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
            onTap: () {},
            child: _navItem(icon: Icons.bar_chart, label: "Analisis", active: true),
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
    );
  }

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

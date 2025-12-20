import 'package:flutter/material.dart';

class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF7A769F), // Updated background color
      // Removed BottomNavigationBar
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _mainCard(BuildContext context) {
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
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Y-Axis
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('150', style: TextStyle(color: Colors.grey, fontSize: 10)),
                    Text('100', style: TextStyle(color: Colors.grey, fontSize: 10)),
                    Text('50', style: TextStyle(color: Colors.grey, fontSize: 10)),
                    Text('0', style: TextStyle(color: Colors.grey, fontSize: 10)),
                  ],
                ),
                const SizedBox(width: 10),
                // Chart Bars
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _barWithLabel(height: 120, label: '', color: const Color(0xFFF48FB1)), // Pink
                      _barWithLabel(height: 110, label: '', color: const Color(0xFFD81B60)), // Dark Pink
                      _barWithLabel(height: 70, label: '', color: const Color(0xFF6A1B9A)), // Purple
                      _barWithLabel(height: 90, label: '', color: const Color(0xFF5C6BC0)), // Indigo
                      _barWithLabel(height: 115, label: '', color: const Color(0xFF9FA8DA)), // Light Indigo
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          /// === LEGEND ===
          Wrap(
            spacing: 20,
            runSpacing: 12,
            children: [
              _legend(const Color(0xFFF48FB1), "Konsumsi"),
              _legend(const Color(0xFF6A1B9A), "Obat-obatan"), // Swapped color to match design
              _legend(const Color(0xFFD81B60), "Barang Rumah\nTangga"), // Swapped color
              _legend(const Color(0xFF5C6BC0), "Alat Tulis"),
              _legend(const Color(0xFF9FA8DA), "Perawatan\nKecantikan"),
            ],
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
                        value: 0.75,
                        strokeWidth: 20,
                        backgroundColor: const Color(0xFF9FA8DA), // Light Indigo ring
                        valueColor:
                            AlwaysStoppedAnimation(const Color(0xFFF48FB1)), // Pink segment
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
              const Expanded(
                child: Text(
                  "Pergerakan\nstok dalam 1\nbulan terakhir",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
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
                value: "1.234",
                iconColor: const Color(0xFF7A769F), // Purple
                iconBgColor: const Color(0xFF7A769F),
              ),
              _totalCard(
                icon: Icons.arrow_downward_rounded,
                label: "Total Barang Keluar",
                value: "892",
                iconColor: const Color(0xFFF48FB1), // Pink
                iconBgColor: const Color(0xFFF48FB1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _barWithLabel({required double height, required String label, required Color color}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 28,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4), // Less rounded
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.black54),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _legend(Color color, String text) {
  return SizedBox(
    width: 150, // samakan lebar setiap legend (bisa diganti 140–170)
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
      width: 140, // Slightly smaller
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
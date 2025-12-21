import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'item.dart';
import 'api_service.dart';

class StockAuditPage extends StatefulWidget {
  final Item item;

  const StockAuditPage({super.key, required this.item});

  @override
  State<StockAuditPage> createState() => _StockAuditPageState();
}

class _StockAuditPageState extends State<StockAuditPage> {
  final TextEditingController qtyCtrl = TextEditingController();
  final TextEditingController notesCtrl = TextEditingController();

  String selectedType = "koreksi"; // Default ke koreksi untuk audit
  String? selectedReason;
  List<dynamic> _history = [];
  bool _loadingHistory = true;

  // COLOR PALETTE - PROFESSIONAL & AUDIT READY
  final Color primaryDark = const Color(0xFF47385B);
  final Color accentPurple = const Color(0xFF72749A);
  final Color bgGray = const Color(0xFFF8F9FD);
  final Color auditGold = const Color(0xFFB8860B);

  final List<Map<String, dynamic>> reasons = [
    {'label': 'Rusak', 'icon': Icons.broken_image_outlined, 'color': Colors.orange},
    {'label': 'Hilang', 'icon': Icons.search_off_outlined, 'color': Colors.red},
    {'label': 'Salah input', 'icon': Icons.edit_attributes_outlined, 'color': Colors.blue},
    {'label': 'Retur supplier', 'icon': Icons.assignment_return_outlined, 'color': Colors.teal},
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _loadingHistory = true);
    final data = await ApiService.getStockAdjustments(widget.item.id!);
    setState(() {
      _history = data;
      _loadingHistory = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGray,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.close, color: primaryDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Audit & Penyesuaian Stok",
          style: GoogleFonts.roboto(
            color: primaryDark,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _itemHeader(),
            _auditForm(),
            _historySection(),
            const SizedBox(height: 100), // Space for bottom bar
          ],
        ),
      ),
      bottomNavigationBar: _bottomAction(),
    );
  }

  Widget _itemHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Row(
        children: [
          Hero(
            tag: 'item-audit-${widget.item.id}',
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: widget.item.image.startsWith('data:image') 
                    ? MemoryImage(base64Decode(widget.item.image.split(',').last)) as ImageProvider
                    : AssetImage(widget.item.image),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item.name,
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Kode: ${widget.item.code}",
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accentPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "Stok Saat Ini: ${widget.item.stok}",
                    style: TextStyle(
                      color: accentPurple,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _auditForm() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // JENIS PENYESUAIAN SELECTOR (CHIPS)
          Text(
            "Tipe Penyesuaian",
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _typeChip("koreksi", "Koreksi (Audit)", Icons.analytics_outlined),
              const SizedBox(width: 10),
              _typeChip("masuk", "Masuk", Icons.add_circle_outline),
              const SizedBox(width: 10),
              _typeChip("keluar", "Keluar", Icons.remove_circle_outline),
            ],
          ),

          const SizedBox(height: 25),

          // JUMLAH INPUT
          Text(
            selectedType == "koreksi" ? "Perubahan Jumlah (+/-)" : "Jumlah Barang",
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: qtyCtrl,
            keyboardType: TextInputType.numberWithOptions(signed: true),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              hintText: "0",
              prefixIcon: Icon(Icons.inventory_sharp, color: accentPurple),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),

          const SizedBox(height: 25),

          // ALASAN (HANYA JIKA KOREKSI)
          if (selectedType == "koreksi") ...[
            Row(
              children: [
                Text(
                  "Alasan Koreksi",
                  style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(width: 6),
                const Text("*WAJIB", style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: reasons.length,
              itemBuilder: (context, index) {
                final r = reasons[index];
                final isSelected = selectedReason == r['label'];
                return GestureDetector(
                  onTap: () => setState(() => selectedReason = r['label']),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? r['color'].withOpacity(0.1) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? r['color'] : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(r['icon'], size: 18, color: isSelected ? r['color'] : Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          r['label'],
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? r['color'] : Colors.grey[700],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],

          const SizedBox(height: 25),

          // CATATAN TAMBAHAN
          Text(
            "Catatan Audit (Opsional)",
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: notesCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: "Tambahkan keterangan detail di sini...",
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 30),
          
          // AUDIT INFO BANNER
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF9E6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: auditGold.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, color: auditGold, size: 24),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    "Setiap perubahan stok akan dicatat secara permanen dalam histori audit sistem untuk validasi inventaris.",
                    style: TextStyle(fontSize: 12, color: Color(0xFF665522), height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeChip(String type, String label, IconData icon) {
    bool isSelected = selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          selectedType = type;
          if (type != "koreksi") selectedReason = null;
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? accentPurple : Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? [BoxShadow(color: accentPurple.withOpacity(0.3), blurRadius: 4, offset: Offset(0, 2))] : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey[600], size: 20),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[600],
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomAction() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryDark,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          onPressed: _saveAdjustment,
          child: Text(
            "Simpan & Catat Histori",
            style: GoogleFonts.roboto(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  void _saveAdjustment() async {
    int qty = int.tryParse(qtyCtrl.text) ?? 0;
    
    if (qty == 0) {
      _showError("Jumlah perubahan kartu stok tidak boleh nol.");
      return;
    }

    if (selectedType == "koreksi" && selectedReason == null) {
      _showError("Harap pilih alasan koreksi stok untuk keperluan audit.");
      return;
    }

    // Logic final reason
    String finalReason = selectedType == "koreksi" 
        ? "[Audit: $selectedReason] ${notesCtrl.text}" 
        : (selectedType == "masuk" ? "Penerimaan Barang" : "Pengeluaran Barang");

    try {
      var res = await ApiService.stockAdjustment(
        itemId: widget.item.id!,
        type: selectedType,
        quantity: qty,
        reason: finalReason,
      );

      if (context.mounted) {
        if (res['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Audit Berhasil: Stok telah diperbarui dan dicatat."),
              backgroundColor: Colors.green,
            ),
          );
          _loadHistory();
          qtyCtrl.clear();
          notesCtrl.clear();
          setState(() => selectedReason = null);
          // Navigator.pop(context, true); // Keep open to show history
        } else {
          _showError(res['message'] ?? "Gagal menyimpan audit.");
        }
      }
    } catch (e) {
      if (context.mounted) _showError("Terjadi kesalahan sistem: $e");
    }
  }

  Widget _historySection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(Icons.history_edu, color: primaryDark, size: 20),
              const SizedBox(width: 8),
              Text(
                "Histori Bukti & Audit Trail",
                style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 16, color: primaryDark),
              ),
            ],
          ),
          const SizedBox(height: 15),
          if (_loadingHistory)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
          else if (_history.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text("Belum ada histori audit untuk barang ini.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _history.length,
              itemBuilder: (context, index) {
                final h = _history[index];
                final isPlus = h['adjustment_type'] == 'masuk';
                final isMinus = h['adjustment_type'] == 'keluar';
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isPlus ? Colors.green.withOpacity(0.1) : (isMinus ? Colors.red.withOpacity(0.1) : Colors.blue.withOpacity(0.1)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              h['adjustment_type'].toString().toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isPlus ? Colors.green : (isMinus ? Colors.red : Colors.blue),
                              ),
                            ),
                          ),
                          Text(
                            h['created_at'].toString().substring(0, 16),
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            "${isPlus ? '+' : (isMinus ? '-' : '')}${h['quantity']}",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isPlus ? Colors.green : (isMinus ? Colors.red : Colors.blueGrey),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              h['reason'] ?? 'Tanpa keterangan',
                              style: const TextStyle(fontSize: 13, color: Color(0xFF444444)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

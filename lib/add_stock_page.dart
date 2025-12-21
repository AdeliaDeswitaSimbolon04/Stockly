import 'package:flutter/material.dart';
import 'dart:convert';
import 'item.dart';
import 'api_service.dart';

class AddStockPage extends StatefulWidget {
  final Item item;

  const AddStockPage({super.key, required this.item});

  @override
  State<AddStockPage> createState() => _AddStockPageState();
}

class _AddStockPageState extends State<AddStockPage> {
  final TextEditingController qtyCtrl = TextEditingController();
  final TextEditingController hargaModalCtrl = TextEditingController();
  final TextEditingController hargaCtrl = TextEditingController();
  final TextEditingController pemasokCtrl = TextEditingController();
  final TextEditingController tanggalCtrl = TextEditingController();
  final TextEditingController batchCtrl = TextEditingController();
  final TextEditingController expiryCtrl = TextEditingController();

  String selectedType = "masuk";
  String? selectedReason;

  // WARNA BARU SESUAI DESAIN
  final Color bgPink = const Color(0xFFC9A6AF);
  final Color purple = const Color(0xFF6C6B94);
  final Color softPurple = const Color(0xFFC9C3D7);

  @override
  void initState() {
    super.initState();
    if (widget.item.hargaJual > 0) {
      hargaCtrl.text = widget.item.hargaJual.toStringAsFixed(0);
    }
    // Set default date to today
    DateTime now = DateTime.now();
    tanggalCtrl.text = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    
    // Set existing batch/expiry if any
    batchCtrl.text = widget.item.batchNumber ?? "";
    expiryCtrl.text = widget.item.expiryDate ?? "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgPink,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            _header(context),
            Expanded(child: _content()),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back, color: purple),
          onPressed: () => Navigator.pop(context),
        ),
        Text(
          "Kelola Stok",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: purple,
          ),
        ),
      ],
    );
  }

  Widget _content() {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xfff1b6c9), // pink terang
            Color(0xffe2d5e9), // ungu muda lembut
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Penyesuaian Stok",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xff47385B),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: widget.item.image.startsWith('data:image')
                    ? Image.memory(base64Decode(widget.item.image.split(',').last), width: 70, height: 70, fit: BoxFit.cover)
                    : Image.asset(widget.item.image, width: 70, height: 70, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xff47385B),
                        ),
                      ),
                      Text(
                        "Stok Saat Ini: ${widget.item.stok}",
                        style: const TextStyle(color: Color(0xff47385B)),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            _input(
              "Jumlah Stok Masuk (+)", 
              qtyCtrl, 
              hint: "Masukkan jumlah barang baru...",
              isNumber: true
            ),

            if (selectedType == "masuk") ...[
              _input("Harga Jual", hargaCtrl, hint: "Contoh: 15000", isNumber: true),
              _input("Harga Modal (Opsional)", hargaModalCtrl, hint: "Contoh: 10000", isNumber: true),
              _input("Pemasok (Opsional)", pemasokCtrl, hint: "Contoh: PT Calbee Wings"),
              _dateInput("Tanggal Masuk Barang", tanggalCtrl),

              const SizedBox(height: 15),
              const Divider(),
              const SizedBox(height: 15),

              const Text(
                "Batch & Expiry (Opsional)",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff47385B),
                ),
              ),
              const SizedBox(height: 10),

              _input("Nomor Batch", batchCtrl, hint: "Contoh: BATCH-001"),
              _dateInput("Tanggal Kadaluarsa", expiryCtrl, hint: "Pilih tanggal kadaluarsa"),
            ],

            const SizedBox(height: 25),

            // BUTTON SIMPAN
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _saveAdjustment,
              child: const Text(
                "Simpan Perubahan",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),

            const SizedBox(height: 10),

            // BUTTON BATALKAN
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: purple, width: 1.4),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Batalkan",
                style: TextStyle(color: purple, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _adjustmentTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Jenis Penyesuaian", style: TextStyle(fontSize: 14, color: Color(0xff47385B))),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: softPurple),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedType,
              isExpanded: true,
              items: [
                const DropdownMenuItem(value: "masuk", child: Text("Stok Masuk (+)")),
                const DropdownMenuItem(value: "keluar", child: Text("Stok Keluar (-)")),
                const DropdownMenuItem(value: "koreksi", child: Text("Koreksi Stok (Audit)")),
              ],
              onChanged: (val) {
                if (val != null) setState(() {
                  selectedType = val;
                  if (val != "koreksi") selectedReason = null;
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _reasonDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Alasan Koreksi (WAJIB)", style: TextStyle(fontSize: 14, color: Color(0xff47385B))),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: softPurple),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedReason,
              hint: const Text("Pilih alasan..."),
              isExpanded: true,
              items: [
                "Rusak",
                "Hilang",
                "Salah input",
                "Retur supplier"
              ].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => selectedReason = val);
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _input(String title, TextEditingController ctrl, {String? hint, bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, color: Color(0xff47385B)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: isNumber ? const TextInputType.numberWithOptions(signed: true) : TextInputType.text,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: softPurple),
              borderRadius: BorderRadius.circular(12),
            ),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: softPurple),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _dateInput(String title, TextEditingController ctrl, {String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 14, color: Color(0xff47385B))),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          readOnly: true,
          onTap: () async {
            DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (pickedDate != null) {
              ctrl.text = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
            }
          },
          decoration: InputDecoration(
            hintText: hint ?? "Pilih tanggal",
            suffixIcon: Icon(Icons.calendar_today, color: purple),
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: softPurple),
              borderRadius: BorderRadius.circular(12),
            ),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: softPurple),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _saveAdjustment() async {
    int qty = int.tryParse(qtyCtrl.text) ?? 0;
    
    if (qty == 0) {
      _showError("Jumlah tidak boleh 0");
      return;
    }

    if (selectedType == "koreksi" && selectedReason == null) {
      _showError("Pilih alasan koreksi");
      return;
    }

    try {
      // Invert qty if it's 'keluar'
      int finalQty = selectedType == "keluar" ? qty : qty;
      // Note: stock_adjustment.php handles the math based on type.
      
      double? updatedPrice = double.tryParse(hargaCtrl.text);
      String? entryDate = tanggalCtrl.text.isNotEmpty ? tanggalCtrl.text : null;
      
      var res = await ApiService.stockAdjustment(
        itemId: widget.item.id!,
        type: selectedType,
        quantity: finalQty,
        reason: selectedType == "koreksi" ? selectedReason : (selectedType == "masuk" ? "Stock In" : "Stock Out"),
        hargaJual: updatedPrice,
        date: entryDate,
        batchNumber: batchCtrl.text.isEmpty ? null : batchCtrl.text,
        expiryDate: expiryCtrl.text.isEmpty ? null : expiryCtrl.text,
      );

      if (context.mounted) {
        if (res['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Stok berhasil diperbarui!")),
          );
          Navigator.pop(context, true);
        } else {
          _showError(res['message'] ?? "Gagal memperbarui stok");
        }
      }
    } catch (e) {
      if (context.mounted) _showError("Terjadi kesalahan: $e");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'api_service.dart';
import 'dart:io';

class AddNewProductPage extends StatefulWidget {
  const AddNewProductPage({super.key});

  @override
  State<AddNewProductPage> createState() => _AddNewProductPageState();
}

class _AddNewProductPageState extends State<AddNewProductPage> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController codeCtrl = TextEditingController();
  final TextEditingController stockCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();
  final TextEditingController expiryCtrl = TextEditingController();

  String selectedCategory = "Makanan & Minuman";
  String selectedImagePath = "lib/assets/default.png";
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  
  // WARNA SESUAI DESAIN
  final Color bgPink = const Color(0xFFC9A6AF);
  final Color purple = const Color(0xFF6C6B94);
  final Color softPurple = const Color(0xFFC9C3D7);

  final List<String> categories = [
    "Makanan & Minuman",
    "Kosmetik",
    "Obat-Obatan",
    "Toiletries",
  ];

  final List<String> availableImages = [
    "lib/assets/default.png",
    "lib/assets/potabee.png",
    "lib/assets/dairymilk.png",
    "lib/assets/milo.png",
    "lib/assets/pocari.png",
    "lib/assets/marie.png",
    "lib/assets/emina.png",
    "lib/assets/bedak.png",
    "lib/assets/nivea.png",
    "lib/assets/lips.png",
    "lib/assets/sunscreen.png",
    "lib/assets/combi.png",
    "lib/assets/konicare.png",
    "lib/assets/panadol.png",
    "lib/assets/telon.png",
    "lib/assets/fever.png",
    "lib/assets/biore.png",
    "lib/assets/cetaphil.png",
    "lib/assets/odol.png",
    "lib/assets/labo.png",
    "lib/assets/zwitsal.png",
  ];

  @override
  void dispose() {
    nameCtrl.dispose();
    codeCtrl.dispose();
    stockCtrl.dispose();
    priceCtrl.dispose();
    expiryCtrl.dispose();
    super.dispose();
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
          "Tambah Produk Baru",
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
              "Informasi Produk",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xff47385B),
              ),
            ),

            const SizedBox(height: 20),

            _input("Nama Produk *", nameCtrl, hint: "Contoh: Chitato Rasa Sapi Panggang"),
            _input("Kode Produk *", codeCtrl, hint: "Contoh: CHT001"),
            
            // Upload Foto
            _imageUploadSection(),
            
            // Dropdown Kategori
            _categoryDropdown(),
            
            _input("Stok Awal", stockCtrl, hint: "Contoh: 50", isNumber: true),
             _input("Harga Jual *", priceCtrl, hint: "Contoh: 15000", isNumber: true),
            _dateInput("Tanggal Kadaluarsa", expiryCtrl),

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
              onPressed: _saveProduct,
              child: const Text(
                "Simpan Produk",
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
          keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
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

  Widget _dateInput(String title, TextEditingController ctrl) {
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
              firstDate: DateTime.now(),
              lastDate: DateTime(2100),
            );
            if (pickedDate != null) {
              ctrl.text = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
            }
          },
          decoration: InputDecoration(
            hintText: "Pilih tanggal kadaluarsa",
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

  Widget _categoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Kategori *",
          style: TextStyle(fontSize: 14, color: Color(0xff47385B)),
        ),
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
              value: selectedCategory,
              isExpanded: true,
              icon: Icon(Icons.arrow_drop_down, color: purple),
              items: categories.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    selectedCategory = newValue;
                  });
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _imageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Foto Produk",
          style: TextStyle(fontSize: 14, color: Color(0xff47385B)),
        ),
        const SizedBox(height: 6),
        
        // Preview gambar
        Container(
          width: double.infinity,
          height: 150,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: softPurple, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _imageFile != null
                ? (kIsWeb 
                    ? Image.network(_imageFile!.path, fit: BoxFit.cover) 
                    : Image.file(File(_imageFile!.path), fit: BoxFit.cover))
                : Image.asset(
                    selectedImagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(Icons.image_not_supported, size: 50),
                      );
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        
        Row(
          children: [
            // Button Pick Gallery
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library, size: 18),
                label: const Text("Pilih dari Galeri"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Reset Button
            if (_imageFile != null)
              IconButton(
                onPressed: () => setState(() => _imageFile = null),
                icon: const Icon(Icons.delete, color: Colors.red),
                tooltip: "Hapus foto kustom",
              ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // TIP for Emulator Users
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 16, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  kIsWeb 
                    ? "Gunakan browser untuk upload file dari laptop." 
                    : (Platform.isWindows 
                        ? "File explorer akan terbuka." 
                        : "Emulator hanya bisa akses galeri emulator, bukan laptop. Jalankan di Windows untuk akses file laptop."),
                  style: const TextStyle(fontSize: 11, color: Colors.blue),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),
        
        // Dropdown pilih gambar (Hanya jika belum pilih foto kustom)
        if (_imageFile == null) ...[
          const Text("Atau pilih dari katalog:", style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: softPurple),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedImagePath,
                isExpanded: true,
                icon: Icon(Icons.arrow_drop_down, color: purple),
                items: availableImages.map((String imagePath) {
                  String imageName = imagePath.split('/').last.replaceAll('.png', '');
                  return DropdownMenuItem<String>(
                    value: imagePath,
                    child: Text(imageName),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      selectedImagePath = newValue;
                    });
                  }
                },
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 40,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
        });
      }
    } catch (e) {
      _showError("Gagal mengambil gambar: $e");
    }
  }

  void _saveProduct() async {
    if (nameCtrl.text.isEmpty) {
      _showError("Nama produk harus diisi");
      return;
    }
    if (codeCtrl.text.isEmpty) {
      _showError("Kode produk harus diisi");
      return;
    }
    if (priceCtrl.text.isEmpty) {
      _showError("Harga jual harus diisi");
      return;
    }

    String stockClean = stockCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    String priceClean = priceCtrl.text.replaceAll(RegExp(r'[^0-9.]'), ''); // Allow dot for decimals

    int stock = int.tryParse(stockClean) ?? 0;
    double price = double.tryParse(priceClean) ?? 0;

    String imagePath = selectedImagePath;
    if (_imageFile != null) {
      final bytes = await _imageFile!.readAsBytes();
      imagePath = "data:image/png;base64,${base64Encode(bytes)}";
    }

    try {
      var res = await ApiService.addItem({
        'name': nameCtrl.text,
        'code': codeCtrl.text,
        'category': selectedCategory,
        'image': imagePath,
        'masuk': stock,
        'keluar': 0,
        'stok': stock,
        'harga_jual': price,
        'expiry_date': expiryCtrl.text.isEmpty ? null : expiryCtrl.text,
      });

      if (context.mounted) {
        if (res['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Produk berhasil ditambahkan!")),
          );
          Navigator.pop(context, true);
        } else {
          _showError(res['message'] ?? "Gagal menambahkan produk");
        }
      }
    } catch (e) {
      if (context.mounted) _showError("Gagal menyimpan: $e");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}

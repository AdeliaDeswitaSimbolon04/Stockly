import 'dart:convert';
import 'package:flutter/foundation.dart'; // Perlu untuk kIsWeb & defaultTargetPlatform
import 'package:http/http.dart' as http;

class ApiService {
  // === CONFIGURATION ===
  // Jika Anda menjalankan PHP server di folder 'backend', gunakan PORT 8000.
  // Pastikan MySQL (XAMPP) sudah RUNNING.
  
  static String get baseUrl {
    if (kIsWeb) {
      // Untuk Browser (Chrome/Edge)
      return "http://localhost:8000/backend"; 
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      // Untuk Emulator Android (10.0.2.2 adalah alias ke localhost PC Anda)
      return "http://10.0.2.2:8000/backend"; 
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      // Untuk Simulator iOS
      return "http://localhost:8000/backend";
    } else {
      // Untuk Windows Desktop / Lainnya
      return "http://localhost:8000/backend"; 
    }
  }

  // Helper untuk log error yang lebih rapi
  static void _logError(String method, dynamic e) {
    debugPrint("ApiService Error [$method]: $e");
  }

  static String _getConnectionTip() {
    return "\n\nTips:\n"
           "1. Pastikan XAMPP (Apache & MySQL) sudah Start.\n"
           "2. Buka Terminal di VS Code, jalankan perintah:\n"
           "   php -S 0.0.0.0:8000\n"
           "   (PENTING: Jalankan perintah ini di ROOT folder project, bukan di dalam folder backend agar path /backend/ bisa terbaca).\n"
           "3. Jika di Emulator, pastikan internet aktif.";
  }

  // === AUTHENTICATION ===

  // Register
  static Future<Map<String, dynamic>> registerUser(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "status": "error", 
          "message": "Server Error (${response.statusCode}): ${response.reasonPhrase}"
        };
      }
    } catch (e) {
      _logError("registerUser", e);
      return {
        "status": "error", 
        "message": "Gagal terhubung ke server. $e ${_getConnectionTip()}"
      };
    }
  }

  // Login
  static Future<Map<String, dynamic>> loginUser(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "status": "error", 
          "message": "Login Gagal (${response.statusCode})"
        };
      }
    } catch (e) {
      _logError("loginUser", e);
      return {
        "status": "error", 
        "message": "Koneksi Error. Pastikan server nyala. $e"
      };
    }
  }

  // === ITEMS ===

  // Get Items
  static Future<List<dynamic>> getItems({String? category, String? search}) async {
    try {
      final Map<String, String> queryParameters = {};
      if (category != null) queryParameters['category'] = category;
      if (search != null) queryParameters['search'] = search;

      final Uri uri = Uri.parse('$baseUrl/get_items.php').replace(queryParameters: queryParameters);
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return [];
      }
    } catch (e) {
      _logError("getItems", e);
      return [];
    }
  }

  // Add Item
  static Future<Map<String, dynamic>> addItem(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_item.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"status": "error", "message": "Server error: ${response.statusCode}"};
      }
    } catch (e) {
      _logError("addItem", e);
      return {"status": "error", "message": "Connection error"};
    }
  }

  // Update Item
  static Future<Map<String, dynamic>> updateItem(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_item.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"status": "error", "message": "Update Gagal (${response.statusCode})"};
      }
    } catch (e) {
      _logError("updateItem", e);
      return {"status": "error", "message": "Koneksi Bermasalah"};
    }
  }

  // Update Profile
  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
     try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_profile.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"status": "error", "message": "Server error: ${response.statusCode}"};
      }
    } catch (e) {
      _logError("updateProfile", e);
      return {"status": "error", "message": "Connection error"};
    }
  }

  // Change Password
  static Future<Map<String, dynamic>> changePassword(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/change_password.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"status": "error", "message": "Gagal ganti password"};
      }
    } catch (e) {
      _logError("changePassword", e);
      return {"status": "error", "message": "Terjadi kesalahan koneksi"};
    }
  }

  // Delete Item
  static Future<Map<String, dynamic>> deleteItem(int id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_item.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"status": "error", "message": "Gagal menghapus data"};
      }
    } catch (e) {
      _logError("deleteItem", e);
      return {"status": "error", "message": "Koneksi Error"};
    }
  }

  /**
   * Fungsi untuk mengambil data notifikasi dari backend.
   * Mengembalikan List of dynamic yang berisi detail stok rendah atau barang kadaluarsa.
   */
  static Future<List<dynamic>> getNotifications() async {
    try {
      // Melakukan request GET ke endpoint get_notifications.php dengan timeout 10 detik
      final response = await http.get(Uri.parse('$baseUrl/get_notifications.php')).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        // Jika berhasil, decode JSON dan pastikan hasilnya berbentuk List
        final decoded = jsonDecode(response.body);
        return decoded is List ? decoded : [];
      } else {
        // Jika status code bukan 200 (error server), kembalikan list kosong
        return [];
      }
    } catch (e) {
      // Jika terjadi kesalahan koneksi atau timeout, log error dan kembalikan list kosong agar app tidak crash
      _logError("getNotifications", e);
      return [];
    }
  }

  // Stock Adjustment
  static Future<Map<String, dynamic>> stockAdjustment({
    required int itemId,
    required String type,
    required int quantity,
    String? reason,
    double? hargaJual,
    String? date,
    String? batchNumber,
    String? expiryDate,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/stock_adjustment.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "item_id": itemId,
          "adjustment_type": type,
          "quantity": quantity,
          "reason": reason,
          "harga_jual": hargaJual,
          "date": date,
          "batch_number": batchNumber,
          "expiry_date": expiryDate,
        }),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"status": "error", "message": "Adjustment Gagal"};
      }
    } catch (e) {
      _logError("stockAdjustment", e);
      return {"status": "error", "message": "Connection error"};
    }
  }

  // Get Stock Adjustments for an item
  static Future<List<dynamic>> getStockAdjustments(int itemId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_adjustments.php?item_id=$itemId'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return [];
      }
    } catch (e) {
      _logError("getStockAdjustments", e);
      return [];
    }
  }
}

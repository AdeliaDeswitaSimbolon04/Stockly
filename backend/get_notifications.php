<?php
/**
 * API Untuk Mengambil Notifikasi Stok dan Kadaluarsa
 * Digunakan oleh aplikasi Flutter untuk menampilkan peringatan di halaman notifikasi dan pop-up.
 */
require 'connection.php';

// Konfigurasi ambang batas (Threshold)
$low_stock_threshold = 30;    // Batas stok tipis
$expiry_threshold_days = 30;  // Batas hari hampir kadaluarsa

$notifications = [];

/**
 * 1. CEK STOK MENIPIS
 * Mengambil barang yang stoknya di atas 0 tapi di bawah threshold.
 */
$sql_low_stock = "SELECT id, name, stok as quantity, category FROM items WHERE stok <= $low_stock_threshold AND stok > 0";
$result_low_stock = $conn->query($sql_low_stock);
if ($result_low_stock) {
    while ($row = $result_low_stock->fetch_assoc()) {
        $notifications[] = [
            "id" => $row['id'],
            "title" => "Stok Menipis: " . $row['name'],
            "message" => "Sisa stok tinggal " . $row['quantity'] . " unit. Segera lakukan pemesanan ulang untuk kategori " . $row['category'] . ".",
            "type" => "warning", // Menentukan warna oranye di UI
            "category" => "stock",
            "quantity" => $row['quantity']
        ];
    }
}

/**
 * 2. CEK HAMPIR KADALUARSA (EXPIRING SOON)
 * Mencari barang yang akan kadaluarsa dalam kurun waktu 30 hari ke depan.
 */
$sql_expiry = "SELECT id, name, expiry_date, batch_number, DATEDIFF(expiry_date, CURDATE()) as days_left 
               FROM items 
               WHERE expiry_date IS NOT NULL 
               AND expiry_date <= DATE_ADD(CURDATE(), INTERVAL $expiry_threshold_days DAY)
               AND expiry_date >= CURDATE()";
$result_expiry = $conn->query($sql_expiry);
if ($result_expiry) {
    while ($row = $result_expiry->fetch_assoc()) {
        $days = $row['days_left'];
        // Format pesan waktu agar lebih manusiawi
        $time_msg = ($days == 0) ? "hari ini" : "dalam $days hari";
        $notifications[] = [
            "id" => $row['id'],
            "title" => "Mendekati Kadaluarsa",
            "message" => $row['name'] . " (Batch: " . $row['batch_number'] . ") akan kadaluarsa $time_msg pada " . date('d M Y', strtotime($row['expiry_date'])) . ".",
            "type" => "warning",
            "category" => "expiry",
            "days_left" => $days
        ];
    }
}

/**
 * 2b. CEK SUDAH KADALUARSA (EXPIRED)
 * Mencari barang yang tanggal kadaluarsanya sudah lewat dari tanggal hari ini.
 */
$sql_expired = "SELECT id, name, expiry_date, batch_number FROM items WHERE expiry_date IS NOT NULL AND expiry_date < CURDATE()";
$result_expired = $conn->query($sql_expired);
if ($result_expired) {
    while ($row = $result_expired->fetch_assoc()) {
        $notifications[] = [
            "id" => $row['id'],
            "title" => "⚠️ SUDAH KADALUARSA ⚠️",
            "message" => "PERINGATAN: " . $row['name'] . " telah kadaluarsa sejak " . date('d M Y', strtotime($row['expiry_date'])) . ". Segera musnahkan atau tarik dari stok!",
            "type" => "danger", // Menentukan warna merah di UI
            "category" => "expiry"
        ];
    }
}

/**
 * 3. CEK STOK HABIS (OUT OF STOCK)
 * Mencari barang yang stoknya sudah mencapai angka 0.
 */
$sql_out_of_stock = "SELECT id, name, category FROM items WHERE stok <= 0";
$result_out_of_stock = $conn->query($sql_out_of_stock);
if ($result_out_of_stock) {
    while ($row = $result_out_of_stock->fetch_assoc()) {
        $notifications[] = [
            "id" => $row['id'],
            "title" => "Stok Habis!",
            "message" => "Produk " . $row['name'] . " (" . $row['category'] . ") sudah benar-benar habis. Stok saat ini: 0.",
            "type" => "danger",
            "category" => "stock"
        ];
    }
}

// Mengirimkan semua notifikasi dalam format JSON
echo json_encode($notifications);
?>

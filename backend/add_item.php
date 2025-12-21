<?php
require 'connection.php';

$json = file_get_contents('php://input');
$data = json_decode($json, true);

if (isset($data['name']) && isset($data['code'])) {
    $stmt = $conn->prepare("INSERT INTO items (name, code, image, category, masuk, keluar, stok, harga_jual, batch_number, expiry_date) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
    
    // Default values
    $image = isset($data['image']) ? $data['image'] : 'lib/assets/default.png';
    $category = isset($data['category']) ? $data['category'] : 'Uncategorized';
    $masuk = isset($data['masuk']) ? intval($data['masuk']) : 0;
    $keluar = isset($data['keluar']) ? intval($data['keluar']) : 0;
    $stok = isset($data['stok']) ? intval($data['stok']) : 0;
    $harga_jual = isset($data['harga_jual']) ? floatval($data['harga_jual']) : 0.00;
    
    // Batch & Expiry
    $batch = isset($data['batch_number']) ? $data['batch_number'] : null;
    $expiry = (isset($data['expiry_date']) && !empty($data['expiry_date'])) ? $data['expiry_date'] : null;

    $stmt->bind_param("ssssiiidss", 
        $data['name'], 
        $data['code'], 
        $image, 
        $category, 
        $masuk, 
        $keluar, 
        $stok, 
        $harga_jual,
        $batch,
        $expiry
    );

    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Item added"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to add item: " . $stmt->error]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Missing required fields"]);
}
?>

<?php
require 'connection.php';

$json = file_get_contents('php://input');
$data = json_decode($json, true);

if (isset($data['id'])) {
    // Dynamically build update query
    $fields = [];
    $types = "";
    $values = [];

    // Whitelist allowed columns
    $allowed = ['name', 'code', 'image', 'category', 'masuk', 'keluar', 'stok', 'harga_jual', 'last_updated'];

    foreach ($data as $key => $value) {
        if (in_array($key, $allowed)) {
            $fields[] = "$key = ?";
            $values[] = $value;
            // Guess type
            if (is_int($value)) $types .= "i";
            elseif (is_double($value)) $types .= "d";
            else $types .= "s";
        }
    }

    if (empty($fields)) {
        echo json_encode(["status" => "error", "message" => "No valid fields to update"]);
        exit;
    }

    $sql = "UPDATE items SET " . implode(", ", $fields) . " WHERE id = ?";
    $types .= "i"; // for id
    $values[] = $data['id'];

    $stmt = $conn->prepare($sql);
    $stmt->bind_param($types, ...$values);

    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Item updated"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Update failed"]);
    }
}
?>

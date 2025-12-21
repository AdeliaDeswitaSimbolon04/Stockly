<?php
require 'connection.php';

$json = file_get_contents('php://input');
$data = json_decode($json, true);

if (isset($data['item_id']) && isset($data['adjustment_type']) && isset($data['quantity'])) {
    $item_id = intval($data['item_id']);
    $type = $conn->real_escape_string($data['adjustment_type']);
    $qty = intval($data['quantity']);
    $reason = isset($data['reason']) ? $conn->real_escape_string($data['reason']) : '';
    $price = isset($data['harga_jual']) ? floatval($data['harga_jual']) : null;
    $date = isset($data['date']) ? $data['date'] : null;
    $batch = isset($data['batch_number']) ? $data['batch_number'] : null;
    $expiry = (isset($data['expiry_date']) && !empty($data['expiry_date'])) ? $data['expiry_date'] : null;

    $conn->begin_transaction();

    try {
        // 1. Log the adjustment
        if ($date) {
            $stmt_log = $conn->prepare("INSERT INTO stock_adjustments (item_id, adjustment_type, quantity, reason, created_at) VALUES (?, ?, ?, ?, ?)");
            $stmt_log->bind_param("isiss", $item_id, $type, $qty, $reason, $date);
        } else {
            $stmt_log = $conn->prepare("INSERT INTO stock_adjustments (item_id, adjustment_type, quantity, reason) VALUES (?, ?, ?, ?)");
            $stmt_log->bind_param("isis", $item_id, $type, $qty, $reason);
        }
        $stmt_log->execute();

        // 2. Update the item stock
        if ($type === 'masuk') {
            $sql_update = "UPDATE items SET masuk = masuk + ?, stok = stok + ?";
            $params = [$qty, $qty];
            $types = "ii";

            if ($price !== null) {
                $sql_update .= ", harga_jual = ?";
                $params[] = $price;
                $types .= "d";
            }
            if ($batch !== null) {
                $sql_update .= ", batch_number = ?";
                $params[] = $batch;
                $types .= "s";
            }
            if ($expiry !== null) {
                $sql_update .= ", expiry_date = ?";
                $params[] = $expiry;
                $types .= "s";
            }

            $sql_update .= " WHERE id = ?";
            $params[] = $item_id;
            $types .= "i";

            $stmt_update = $conn->prepare($sql_update);
            $stmt_update->bind_param($types, ...$params);
        } else if ($type === 'keluar') {
            $stmt_update = $conn->prepare("UPDATE items SET keluar = keluar + ?, stok = stok - ? WHERE id = ?");
            $stmt_update->bind_param("iii", $qty, $qty, $item_id);
        } else if ($type === 'koreksi') {
            $stmt_update = $conn->prepare("UPDATE items SET stok = stok + ? WHERE id = ?");
            $stmt_update->bind_param("ii", $qty, $item_id);
        }
        
        $stmt_update->execute();
        $conn->commit();

        echo json_encode(["status" => "success", "message" => "Adjustment recorded"]);
    } catch (Exception $e) {
        $conn->rollback();
        echo json_encode(["status" => "error", "message" => $e->getMessage()]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Missing required fields"]);
}
?>

<?php
require 'connection.php';

$json = file_get_contents('php://input');
$data = json_decode($json, true);

if (isset($data['id'])) {
    $id = $data['id'];

    // 1. Delete related stock history first (Manual Cascade)
    // This fixes "Cannot delete or update a parent row: a foreign key constraint fails"
    $stmt_history = $conn->prepare("DELETE FROM stock_adjustments WHERE item_id = ?");
    $stmt_history->bind_param("i", $id);
    $stmt_history->execute();
    $stmt_history->close();

    // 2. Delete the item itself
    $stmt = $conn->prepare("DELETE FROM items WHERE id = ?");
    $stmt->bind_param("i", $id);
    
    if ($stmt->execute()) {
        if ($stmt->affected_rows > 0) {
            echo json_encode(["status" => "success", "message" => "Item deleted successfully"]);
        } else {
            // ID not found
            echo json_encode(["status" => "error", "message" => "Item not found or already deleted"]);
        }
    } else {
        // Return specific SQL error for debugging
        echo json_encode(["status" => "error", "message" => "Failed to delete item. Error: " . $stmt->error]);
    }
    $stmt->close();
} else {
    echo json_encode(["status" => "error", "message" => "No ID provided"]);
}
?>

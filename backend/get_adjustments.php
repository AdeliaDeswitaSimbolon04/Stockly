<?php
require 'connection.php';

$item_id = isset($_GET['item_id']) ? intval($_GET['item_id']) : 0;

if ($item_id > 0) {
    $stmt = $conn->prepare("SELECT * FROM stock_adjustments WHERE item_id = ? ORDER BY created_at DESC LIMIT 10");
    $stmt->bind_param("i", $item_id);
    $stmt->execute();
    $result = $stmt->get_result();
    
    $adjustments = [];
    while ($row = $result->fetch_assoc()) {
        $adjustments[] = $row;
    }
    
    echo json_encode($adjustments);
} else {
    echo json_encode([]);
}
?>

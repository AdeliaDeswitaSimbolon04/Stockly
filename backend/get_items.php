<?php
require 'connection.php';

// PHP handles URL decoding automatically for $_GET
$category = isset($_GET['category']) ? $_GET['category'] : null;
$search = isset($_GET['search']) ? $_GET['search'] : null;

$sql = "SELECT * FROM items WHERE 1=1";

if ($category && $category !== 'null' && $category !== '') {
    $sql .= " AND category = '" . $conn->real_escape_string($category) . "'";
}

if ($search && $search !== 'null' && $search !== '') {
    $search = $conn->real_escape_string($search);
    $sql .= " AND (name LIKE '%$search%' OR code LIKE '%$search%')";
}

$result = $conn->query($sql);
$items = [];

if ($result) {
    while ($row = $result->fetch_assoc()) {
        $items[] = $row;
    }
}

echo json_encode($items);
?>

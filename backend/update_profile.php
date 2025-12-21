<?php
require 'connection.php';

$json = file_get_contents('php://input');
$data = json_decode($json, true);

if (isset($data['id'])) {
    $id = $data['id'];
    $name = $data['name'];
    $email = $data['email'];
    $phone = $data['phone'];
    $user_code = $data['user_code'];

    $stmt = $conn->prepare("UPDATE users SET name=?, email=?, phone=?, user_code=? WHERE id=?");
    $stmt->bind_param("ssssi", $name, $email, $phone, $user_code, $id);

    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Profile updated"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to update profile"]);
    }
}
?>

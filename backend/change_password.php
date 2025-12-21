<?php
require 'connection.php';

$json = file_get_contents('php://input');
$data = json_decode($json, true);

if (isset($data['email']) && isset($data['password'])) {
    $email = $data['email'];
    $password = $data['password'];

    $stmt = $conn->prepare("UPDATE users SET password=? WHERE email=?");
    $stmt->bind_param("ss", $password, $email);

    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Password updated"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to update password"]);
    }
}
?>

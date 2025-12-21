<?php
require 'connection.php';

// Get JSON input
$json = file_get_contents('php://input');
$data = json_decode($json, true);

if (isset($data['email']) && isset($data['password']) && isset($data['name'])) {
    $email = $data['email'];
    $password = $data['password']; 
    $name = $data['name'];
    $phone = isset($data['phone']) ? $data['phone'] : '';
    $user_code = isset($data['user_code']) ? $data['user_code'] : '';

    // Secure check if email exists
    $stmt_check = $conn->prepare("SELECT id FROM users WHERE email = ?");
    $stmt_check->bind_param("s", $email);
    $stmt_check->execute();
    $check = $stmt_check->get_result();

    if ($check->num_rows > 0) {
        echo json_encode(["status" => "error", "message" => "Email already registered"]);
    } else {
        $stmt = $conn->prepare("INSERT INTO users (email, password, name, phone, user_code) VALUES (?, ?, ?, ?, ?)");
        $stmt->bind_param("sssss", $email, $password, $name, $phone, $user_code);
        
        if ($stmt->execute()) {
            echo json_encode(["status" => "success", "message" => "User registered successfully"]);
        } else {
            echo json_encode(["status" => "error", "message" => "Registration failed"]);
        }
    }
} else {
    echo json_encode(["status" => "error", "message" => "Invalid input"]);
}
?>

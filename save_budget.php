<?php
// PresyoJuan — Save Budget Item to SQL
session_start();
header('Content-Type: application/json');

if (!isset($_SESSION['user_id'])) {
    echo json_encode(['success' => false, 'message' => 'Unauthorized']);
    exit();
}

$host = "localhost";
$user = "root";
$pass = "";
$db   = "presyojuan";

$conn = new mysqli($host, $user, $pass, $db);

if ($conn->connect_error) {
    echo json_encode(['success' => false, 'message' => 'Connection failed']);
    exit();
}

// Get POST data
$data = json_decode(file_get_contents('php://input'), true);

if (!$data) {
    echo json_encode(['success' => false, 'message' => 'No data provided']);
    exit();
}

$user_id = $_SESSION['user_id'];
$item_name = $conn->real_escape_string($data['item_name']);
$category = $conn->real_escape_string($data['category']);
$quantity = (int)$data['quantity'];
$unit_price = (float)$data['unit_price'];

$stmt = $conn->prepare("INSERT INTO budget (user_id, item_name, category, quantity, unit_price) VALUES (?, ?, ?, ?, ?)");
$stmt->bind_param("issid", $user_id, $item_name, $category, $quantity, $unit_price);

if ($stmt->execute()) {
    echo json_encode(['success' => true, 'message' => 'Item added to budget!']);
} else {
    echo json_encode(['success' => false, 'message' => 'Failed to save: ' . $conn->error]);
}

$conn->close();
?>

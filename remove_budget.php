<?php
// PresyoJuan — Delete Budget Item from SQL
session_start();
header('Content-Type: application/json');

if (!isset($_SESSION['user_id'])) {
    echo json_encode(['success' => false]);
    exit();
}

$host = "localhost";
$user = "root";
$pass = "";
$db   = "presyojuan";

$conn = new mysqli($host, $user, $pass, $db);

$data = json_decode(file_get_contents('php://input'), true);
$budget_id = (int)$data['id'];
$user_id = $_SESSION['user_id'];

$stmt = $conn->prepare("DELETE FROM budget WHERE budget_id = ? AND user_id = ?");
$stmt->bind_param("ii", $budget_id, $user_id);

if ($stmt->execute()) {
    echo json_encode(['success' => true]);
} else {
    echo json_encode(['success' => false]);
}

$conn->close();
?>

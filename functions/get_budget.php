<?php
// PresyoJuan — Fetch User Budget from SQL
session_start();
header('Content-Type: application/json');

if (!isset($_SESSION['user_id'])) {
    echo json_encode([]);
    exit();
}

$host = "localhost";
$user = "root";
$pass = "";
$db   = "presyojuan";

$conn = new mysqli($host, $user, $pass, $db);

$user_id = $_SESSION['user_id'];
$result = $conn->query("SELECT * FROM budget WHERE user_id = $user_id ORDER BY date_added DESC");

$items = [];
while ($row = $result->fetch_assoc()) {
    $items[] = [
        'id' => $row['budget_id'],
        'name' => $row['item_name'],
        'category' => $row['category'],
        'quantity' => (int)$row['quantity'],
        'price' => (float)$row['unit_price'],
        'total' => (float)$row['total_price']
    ];
}

echo json_encode($items);
$conn->close();
?>

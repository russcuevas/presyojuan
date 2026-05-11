<?xml version="1.0" encoding="UTF-8"?>
<?xml-stylesheet type="text/xsl" href="vendors.xsl"?>
<?php
// PresyoJuan — Dynamic XML Data Source
header('Content-Type: text/xml; charset=utf-8');

$host = "localhost";
$user = "root";
$pass = "";
$db   = "presyojuan";

// 1. Connect to MySQL Server (without DB first to avoid Fatal Error)
$conn = new mysqli($host, $user, $pass);

if ($conn->connect_error) {
    echo '<market><error>MySQL Connection Failed: ' . $conn->connect_error . '</error></market>';
    exit();
}

// 2. Try to select the database
$db_check = $conn->select_db($db);

if (!$db_check) {
    echo '<market>';
    echo '<error>Database "presyojuan" not found. Please import database.sql in phpMyAdmin.</error>';
    echo '<instruction>Go to http://localhost/phpmyadmin, create "presyojuan" database, or just import database.sql directly.</instruction>';
    echo '</market>';
    exit();
}

echo '<market>';

// 3. Fetch Vendors
echo '<vendors>';
$v_result = $conn->query("SELECT * FROM vendors ORDER BY vendor_id");
if ($v_result) {
    while ($v = $v_result->fetch_assoc()) {
        echo '<vendor id="' . $v['vendor_id'] . '">';
        echo '<name>' . htmlspecialchars($v['vendor_name']) . '</name>';
        echo '<location>' . htmlspecialchars($v['location']) . '</location>';
        echo '<contact>' . htmlspecialchars($v['contact']) . '</contact>';
        echo '<rating>' . $v['rating'] . '</rating>';
        echo '</vendor>';
    }
}
echo '</vendors>';

// 4. Fetch Products
echo '<products>';
$p_result = $conn->query("SELECT p.*, c.category_name FROM products p JOIN categories c ON p.category_id = c.category_id ORDER BY c.category_name, p.product_name");
if ($p_result) {
    while ($p = $p_result->fetch_assoc()) {
        echo '<product id="' . $p['product_id'] . '" category="' . htmlspecialchars($p['category_name']) . '">';
        echo '<name>' . htmlspecialchars($p['product_name']) . '</name>';
        echo '<unit>' . htmlspecialchars($p['unit']) . '</unit>';
        echo '<prices>';
        $pr_result = $conn->query("SELECT price FROM prices WHERE product_id = " . $p['product_id'] . " ORDER BY vendor_id");
        if ($pr_result) {
            while ($pr = $pr_result->fetch_assoc()) {
                echo '<price>' . $pr['price'] . '</price>';
            }
        }
        echo '</prices></product>';
    }
}
echo '</products></market>';
$conn->close();
?>

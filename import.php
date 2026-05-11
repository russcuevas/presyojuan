<?php
// PresyoJuan — Auto-Creating XML to SQL Import Logic
header('Content-Type: application/json');
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

$host = "localhost";
$user = "root";
$pass = "";
$db   = "presyojuan";

try {
    // 1. Connect to MySQL Server (no DB yet)
    $conn = new mysqli($host, $user, $pass);

    // 2. Create Database if not exists
    $conn->query("CREATE DATABASE IF NOT EXISTS $db");
    $conn->select_db($db);
    $conn->set_charset("utf8mb4");

    // 3. Create Tables if they don't exist
    $conn->query("CREATE TABLE IF NOT EXISTS vendors (
        vendor_id INT AUTO_INCREMENT PRIMARY KEY,
        vendor_name VARCHAR(100) NOT NULL,
        location VARCHAR(200) NOT NULL,
        contact VARCHAR(50),
        rating DECIMAL(2,1) DEFAULT 0.0
    )");

    $conn->query("CREATE TABLE IF NOT EXISTS categories (
        category_id INT AUTO_INCREMENT PRIMARY KEY,
        category_name VARCHAR(100) NOT NULL UNIQUE
    )");

    $conn->query("CREATE TABLE IF NOT EXISTS products (
        product_id INT AUTO_INCREMENT PRIMARY KEY,
        product_name VARCHAR(150) NOT NULL,
        category_id INT,
        unit VARCHAR(50) NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
    )");

    $conn->query("CREATE TABLE IF NOT EXISTS prices (
        price_id INT AUTO_INCREMENT PRIMARY KEY,
        product_id INT NOT NULL,
        vendor_id INT NOT NULL,
        price DECIMAL(10,2) NOT NULL,
        date_updated DATE DEFAULT (CURRENT_DATE),
        FOREIGN KEY (product_id) REFERENCES products(product_id),
        FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id)
    )");

    $conn->query("CREATE TABLE IF NOT EXISTS users (
        user_id INT AUTO_INCREMENT PRIMARY KEY,
        username VARCHAR(50) NOT NULL UNIQUE,
        password VARCHAR(255) NOT NULL,
        role ENUM('admin', 'guest') DEFAULT 'guest'
    )");

    // Seed default admin user (only admin, password updated to 123456789)
    $conn->query("INSERT IGNORE INTO users (username, password, role) VALUES ('admin', '123456789', 'admin')");

    // Added Budget Table with user_id Foreign Key
    $conn->query("CREATE TABLE IF NOT EXISTS budget (
        budget_id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        item_name VARCHAR(150) NOT NULL,
        category VARCHAR(100),
        quantity INT DEFAULT 1,
        unit_price DECIMAL(10,2) NOT NULL,
        total_price DECIMAL(10,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
        date_added DATE DEFAULT (CURRENT_DATE),
        FOREIGN KEY (user_id) REFERENCES users(user_id)
    )");

    // 4. Process the XML File
    if (!isset($_FILES['xmlFile'])) {
        throw new Exception('No file uploaded');
    }

    $xmlFile = $_FILES['xmlFile']['tmp_name'];
    $xml = simplexml_load_file($xmlFile);
    if (!$xml) throw new Exception('Invalid XML format');

    $conn->begin_transaction();

    // 5. Clean reload (Clear old data to sync with new XML)
    $conn->query("SET FOREIGN_KEY_CHECKS = 0");
    $conn->query("TRUNCATE TABLE prices");
    $conn->query("TRUNCATE TABLE products");
    $conn->query("SET FOREIGN_KEY_CHECKS = 1");

    // 6. Import Vendors
    foreach ($xml->vendors->vendor as $v) {
        $v_id = (int)$v['id'];
        $v_name = (string)$v->name;
        $v_loc = (string)$v->location;
        $v_con = (string)$v->contact;
        $v_rat = (float)$v->rating;

        $stmt = $conn->prepare("REPLACE INTO vendors (vendor_id, vendor_name, location, contact, rating) VALUES (?, ?, ?, ?, ?)");
        $stmt->bind_param("isssd", $v_id, $v_name, $v_loc, $v_con, $v_rat);
        $stmt->execute();
    }

    // 7. Import Products & Prices
    foreach ($xml->products->product as $p) {
        $p_id = (int)$p['id'];
        $p_name = (string)$p->name;
        $p_cat_name = (string)$p['category'];
        $p_unit = (string)$p->unit;

        // Ensure Category exists and get ID
        $stmt_cat = $conn->prepare("INSERT IGNORE INTO categories (category_name) VALUES (?)");
        $stmt_cat->bind_param("s", $p_cat_name);
        $stmt_cat->execute();

        $stmt_get_cat = $conn->prepare("SELECT category_id FROM categories WHERE category_name = ?");
        $stmt_get_cat->bind_param("s", $p_cat_name);
        $stmt_get_cat->execute();
        $cat_id = $stmt_get_cat->get_result()->fetch_assoc()['category_id'];

        // Insert Product
        $stmt_p = $conn->prepare("INSERT INTO products (product_id, product_name, category_id, unit) VALUES (?, ?, ?, ?)");
        $stmt_p->bind_param("isis", $p_id, $p_name, $cat_id, $p_unit);
        $stmt_p->execute();

        // Insert Prices
        $v_idx = 1;
        foreach ($p->prices->price as $price) {
            $val = (float)$price;
            $stmt_pr = $conn->prepare("INSERT INTO prices (product_id, vendor_id, price) VALUES (?, ?, ?)");
            $stmt_pr->bind_param("iid", $p_id, $v_idx, $val);
            $stmt_pr->execute();
            $v_idx++;
        }
    }

    $conn->commit();
    echo json_encode(['success' => true, 'message' => 'Database and Tables created! Data imported successfully.']);
} catch (Exception $e) {
    if (isset($conn)) $conn->rollback();
    echo json_encode(['success' => false, 'message' => 'Import Error: ' . $e->getMessage()]);
}

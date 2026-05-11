-- =====================================================
-- PresyoJuan Database
-- Daily Needs Food Price Comparison System
-- =====================================================

-- Create Database
CREATE DATABASE IF NOT EXISTS presyojuan;
USE presyojuan;

-- =====================================================
-- TABLE: vendors
-- =====================================================
CREATE TABLE IF NOT EXISTS vendors (
    vendor_id INT AUTO_INCREMENT PRIMARY KEY,
    vendor_name VARCHAR(100) NOT NULL,
    location VARCHAR(200) NOT NULL,
    contact VARCHAR(50),
    rating DECIMAL(2,1) DEFAULT 0.0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- TABLE: categories
-- =====================================================
CREATE TABLE IF NOT EXISTS categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description VARCHAR(255)
);

-- =====================================================
-- TABLE: products
-- =====================================================
CREATE TABLE IF NOT EXISTS products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category_id INT,
    unit VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- =====================================================
-- TABLE: prices
-- =====================================================
CREATE TABLE IF NOT EXISTS prices (
    price_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    vendor_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    date_updated DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id)
);

-- =====================================================
-- TABLE: users (RBAC)
-- =====================================================
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'guest') DEFAULT 'guest',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- TABLE: budget
-- =====================================================
CREATE TABLE IF NOT EXISTS budget (
    budget_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    item_name VARCHAR(150) NOT NULL,
    category VARCHAR(100),
    quantity INT DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    date_added DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- SEED DATA: Users (Password is '123' for simplicity in school project)
INSERT INTO users (username, password, role) VALUES 
('admin', '123456789', 'admin');


-- =====================================================
-- SEED DATA: Vendors (5 vendors)
-- =====================================================
INSERT INTO vendors (vendor_name, location, contact, rating) VALUES
('Palengke Central',    'Batangas City Public Market',  '0917-123-4567', 4.5),
('Tindahan ni Aling Nena', 'Brgy. Kumintang Ibaba',    '0918-234-5678', 4.2),
('SM Supermarket',      'SM City Batangas',             '(043) 723-1234', 4.7),
('Puregold Batangas',   'Diversion Road, Batangas',     '(043) 723-5678', 4.3),
('Sari-Sari Store ni Mang Juan', 'Brgy. Bolbok',       '0920-345-6789', 3.8);

-- =====================================================
-- SEED DATA: Categories (10 categories)
-- =====================================================
INSERT INTO categories (category_name, description) VALUES
('Rice & Grains',       'Rice, corn, oats, and other staple grains'),
('Canned Goods',        'Canned meat, fish, fruits, and vegetables'),
('Condiments & Spices', 'Soy sauce, vinegar, salt, pepper, cooking oil'),
('Vegetables',          'Fresh and frozen vegetables'),
('Fruits',              'Fresh local and imported fruits'),
('Meat & Poultry',      'Pork, chicken, beef, and processed meats'),
('Fish & Seafood',      'Fresh and dried fish, shrimp, squid'),
('Dairy & Eggs',        'Milk, cheese, butter, eggs'),
('Beverages',           'Coffee, juice, softdrinks, water'),
('Noodles & Instant',   'Instant noodles, pasta, pancit');

-- =====================================================
-- SEED DATA: Products (50 products)
-- =====================================================
INSERT INTO products (product_name, category_id, unit, description) VALUES
-- Rice & Grains (1)
('Sinandomeng Rice',        1, 'per kilo',   'Premium local white rice'),
('Jasmine Rice',            1, 'per kilo',   'Fragrant long-grain rice'),
('NFA Rice',                1, 'per kilo',   'Government subsidized rice'),
('Dinorado Rice',           1, 'per kilo',   'Special variety Filipino rice'),
('Oatmeal (Quaker)',        1, 'per pack',   '200g instant oatmeal'),

-- Canned Goods (2)
('Century Tuna (155g)',     2, 'per can',    'Tuna flakes in oil'),
('Argentina Corned Beef',   2, 'per can',    '260g corned beef'),
('Ligo Sardines (155g)',    2, 'per can',    'Sardines in tomato sauce'),
('Spam Luncheon Meat',      2, 'per can',    '340g classic spam'),
('CDO Liver Spread',        2, 'per can',    '85g liver spread'),

-- Condiments & Spices (3)
('Datu Puti Soy Sauce',    3, 'per bottle', '1 liter soy sauce'),
('Datu Puti Vinegar',      3, 'per bottle', '1 liter cane vinegar'),
('Cooking Oil (Baguio)',   3, 'per bottle', '1 liter vegetable oil'),
('Iodized Salt (1kg)',     3, 'per pack',   '1 kilo iodized salt'),
('Magic Sarap (8pcs)',     3, 'per pack',   'All-in-one seasoning'),

-- Vegetables (4)
('Potatoes',               4, 'per kilo',   'Fresh white potatoes'),
('Onion (Red)',            4, 'per kilo',   'Red onion, locally grown'),
('Garlic (Local)',         4, 'per kilo',   'Fresh local garlic'),
('Tomato',                 4, 'per kilo',   'Fresh ripe tomatoes'),
('Kangkong (bundle)',      4, 'per bundle', 'Water spinach, 1 bundle'),

-- Fruits (5)
('Banana (Lakatan)',       5, 'per kilo',   'Sweet yellow banana'),
('Mango (Carabao)',        5, 'per kilo',   'Philippine carabao mango'),
('Calamansi',              5, 'per kilo',   'Philippine lime'),
('Watermelon',             5, 'per kilo',   'Fresh seedless watermelon'),
('Papaya',                 5, 'per kilo',   'Ripe papaya fruit'),

-- Meat & Poultry (6)
('Chicken Whole (dressed)',6, 'per kilo',   'Whole dressed chicken'),
('Pork Kasim',             6, 'per kilo',   'Pork shoulder cut'),
('Pork Belly (Liempo)',    6, 'per kilo',   'Pork belly sliced'),
('Ground Beef',            6, 'per kilo',   'Lean ground beef'),
('Hotdog (Purefoods)',     6, 'per pack',   'Regular hotdog 500g'),

-- Fish & Seafood (7)
('Tilapia',                7, 'per kilo',   'Fresh tilapia fish'),
('Bangus (Milkfish)',      7, 'per kilo',   'Fresh milkfish'),
('Galunggong',             7, 'per kilo',   'Round scad / mackerel'),
('Dried Dilis (Anchovies)',7, 'per pack',   '100g dried anchovies'),
('Shrimp (Suahe)',         7, 'per kilo',   'Small fresh shrimp'),

-- Dairy & Eggs (8)
('Eggs (per tray)',        8, 'per tray',   '30 pieces per tray'),
('Bear Brand Milk (300g)', 8, 'per pack',   'Powdered milk'),
('Eden Cheese (160g)',     8, 'per pack',   'Processed cheese'),
('Butter (Anchor 227g)',   8, 'per pack',   'Unsalted butter'),
('Yakult (5-pack)',        8, 'per pack',   'Probiotic drink 5pcs'),

-- Beverages (9)
('Nescafe 3in1 (10 sachets)', 9, 'per pack',  'Instant coffee mix'),
('Tang Juice (25g x 12)',     9, 'per box',   'Powdered juice drink'),
('Coca-Cola 1.5L',            9, 'per bottle', 'Regular cola softdrink'),
('C2 Green Tea (500ml)',      9, 'per bottle', 'Ready-to-drink tea'),
('Absolute Water (1L)',       9, 'per bottle', 'Purified drinking water'),

-- Noodles & Instant (10)
('Lucky Me Pancit Canton',    10, 'per pack', 'Instant pancit canton 60g'),
('Lucky Me Instant Noodles',  10, 'per pack', 'Chicken flavor 55g'),
('Spaghetti Pasta (Del Monte)',10,'per pack', '900g spaghetti noodles'),
('Spaghetti Sauce (UFC)',     10, 'per pack', '1kg sweet style sauce'),
('Bihon (Excellent)',         10, 'per pack', '227g rice noodles');

-- =====================================================
-- SEED DATA: Prices (50 products × 5 vendors = 250 rows)
-- =====================================================

-- Palengke Central (vendor 1) — cheapest for fresh goods
INSERT INTO prices (product_id, vendor_id, price) VALUES
(1,1,48.00),(2,1,55.00),(3,1,38.00),(4,1,58.00),(5,1,45.00),
(6,1,28.00),(7,1,42.00),(8,1,18.00),(9,1,145.00),(10,1,15.00),
(11,1,28.00),(12,1,22.00),(13,1,75.00),(14,1,18.00),(15,1,12.00),
(16,1,60.00),(17,1,120.00),(18,1,180.00),(19,1,50.00),(20,1,10.00),
(21,1,50.00),(22,1,120.00),(23,1,80.00),(24,1,30.00),(25,1,35.00),
(26,1,170.00),(27,1,260.00),(28,1,300.00),(29,1,320.00),(30,1,95.00),
(31,1,110.00),(32,1,180.00),(33,1,140.00),(34,1,55.00),(35,1,320.00),
(36,1,210.00),(37,1,165.00),(38,1,120.00),(39,1,110.00),(40,1,48.00),
(41,1,95.00),(42,1,65.00),(43,1,55.00),(44,1,22.00),(45,1,12.00),
(46,1,9.00),(47,1,8.50),(48,1,68.00),(49,1,58.00),(50,1,22.00);

-- Tindahan ni Aling Nena (vendor 2) — mid-range sari-sari
INSERT INTO prices (product_id, vendor_id, price) VALUES
(1,2,50.00),(2,2,58.00),(3,2,40.00),(4,2,60.00),(5,2,48.00),
(6,2,30.00),(7,2,45.00),(8,2,20.00),(9,2,150.00),(10,2,17.00),
(11,2,30.00),(12,2,25.00),(13,2,78.00),(14,2,20.00),(15,2,14.00),
(16,2,65.00),(17,2,130.00),(18,2,190.00),(19,2,55.00),(20,2,12.00),
(21,2,55.00),(22,2,130.00),(23,2,85.00),(24,2,35.00),(25,2,40.00),
(26,2,180.00),(27,2,270.00),(28,2,310.00),(29,2,330.00),(30,2,100.00),
(31,2,120.00),(32,2,190.00),(33,2,150.00),(34,2,60.00),(35,2,330.00),
(36,2,220.00),(37,2,170.00),(38,2,125.00),(39,2,115.00),(40,2,50.00),
(41,2,100.00),(42,2,68.00),(43,2,58.00),(44,2,25.00),(45,2,15.00),
(46,2,10.00),(47,2,9.50),(48,2,72.00),(49,2,62.00),(50,2,25.00);

-- SM Supermarket (vendor 3) — slightly higher but consistent
INSERT INTO prices (product_id, vendor_id, price) VALUES
(1,3,52.00),(2,3,56.00),(3,3,39.00),(4,3,62.00),(5,3,46.00),
(6,3,29.50),(7,3,44.50),(8,3,19.50),(9,3,148.00),(10,3,16.00),
(11,3,29.00),(12,3,24.00),(13,3,76.00),(14,3,19.00),(15,3,13.00),
(16,3,68.00),(17,3,135.00),(18,3,195.00),(19,3,58.00),(20,3,15.00),
(21,3,52.00),(22,3,135.00),(23,3,82.00),(24,3,32.00),(25,3,38.00),
(26,3,185.00),(27,3,275.00),(28,3,315.00),(29,3,335.00),(30,3,98.00),
(31,3,118.00),(32,3,195.00),(33,3,148.00),(34,3,58.00),(35,3,340.00),
(36,3,215.00),(37,3,168.00),(38,3,122.00),(39,3,112.00),(40,3,49.00),
(41,3,98.00),(42,3,66.00),(43,3,56.00),(44,3,24.00),(45,3,14.00),
(46,3,9.50),(47,3,9.00),(48,3,70.00),(49,3,60.00),(50,3,24.00);

-- Puregold Batangas (vendor 4)
INSERT INTO prices (product_id, vendor_id, price) VALUES
(1,4,49.00),(2,4,54.00),(3,4,38.50),(4,4,59.00),(5,4,44.00),
(6,4,28.50),(7,4,43.00),(8,4,18.50),(9,4,146.00),(10,4,15.50),
(11,4,28.50),(12,4,23.00),(13,4,74.00),(14,4,18.50),(15,4,12.50),
(16,4,63.00),(17,4,125.00),(18,4,185.00),(19,4,52.00),(20,4,11.00),
(21,4,53.00),(22,4,125.00),(23,4,78.00),(24,4,33.00),(25,4,36.00),
(26,4,175.00),(27,4,265.00),(28,4,305.00),(29,4,325.00),(30,4,96.00),
(31,4,115.00),(32,4,185.00),(33,4,145.00),(34,4,56.00),(35,4,325.00),
(36,4,212.00),(37,4,166.00),(38,4,118.00),(39,4,108.00),(40,4,47.00),
(41,4,96.00),(42,4,64.00),(43,4,54.00),(44,4,23.00),(45,4,13.00),
(46,4,9.50),(47,4,8.75),(48,4,69.00),(49,4,59.00),(50,4,23.00);

-- Sari-Sari Store ni Mang Juan (vendor 5) — highest retail
INSERT INTO prices (product_id, vendor_id, price) VALUES
(1,5,55.00),(2,5,60.00),(3,5,42.00),(4,5,65.00),(5,5,50.00),
(6,5,32.00),(7,5,48.00),(8,5,22.00),(9,5,155.00),(10,5,18.00),
(11,5,32.00),(12,5,28.00),(13,5,82.00),(14,5,22.00),(15,5,15.00),
(16,5,70.00),(17,5,140.00),(18,5,200.00),(19,5,60.00),(20,5,15.00),
(21,5,58.00),(22,5,140.00),(23,5,90.00),(24,5,38.00),(25,5,42.00),
(26,5,190.00),(27,5,280.00),(28,5,320.00),(29,5,340.00),(30,5,105.00),
(31,5,125.00),(32,5,200.00),(33,5,155.00),(34,5,65.00),(35,5,350.00),
(36,5,225.00),(37,5,175.00),(38,5,128.00),(39,5,120.00),(40,5,52.00),
(41,5,105.00),(42,5,70.00),(43,5,60.00),(44,5,28.00),(45,5,18.00),
(46,5,11.00),(47,5,10.00),(48,5,75.00),(49,5,65.00),(50,5,28.00);

-- =====================================================
-- USEFUL QUERIES
-- =====================================================

-- 1. Search products by name
-- SELECT * FROM products WHERE product_name LIKE '%rice%';

-- 2. Filter products by category
-- SELECT p.*, c.category_name FROM products p
-- JOIN categories c ON p.category_id = c.category_id
-- WHERE c.category_name = 'Vegetables';

-- 3. Compare prices across vendors for a product
-- SELECT p.product_name, v.vendor_name, pr.price
-- FROM prices pr
-- JOIN products p ON pr.product_id = p.product_id
-- JOIN vendors v ON pr.vendor_id = v.vendor_id
-- WHERE p.product_name LIKE '%Sinandomeng%'
-- ORDER BY pr.price ASC;

-- 4. Find cheapest vendor per product
-- SELECT p.product_name, v.vendor_name, pr.price
-- FROM prices pr
-- JOIN products p ON pr.product_id = p.product_id
-- JOIN vendors v ON pr.vendor_id = v.vendor_id
-- WHERE pr.price = (
--     SELECT MIN(pr2.price) FROM prices pr2 WHERE pr2.product_id = pr.product_id
-- );

-- 5. Budget summary
-- SELECT category, SUM(total_price) AS category_total
-- FROM budget
-- GROUP BY category
-- ORDER BY category_total DESC;

-- 6. Export all data as view
-- CREATE VIEW export_all_prices AS
-- SELECT p.product_name, c.category_name, p.unit, v.vendor_name, v.location, pr.price, pr.date_updated
-- FROM prices pr
-- JOIN products p ON pr.product_id = p.product_id
-- JOIN categories c ON p.category_id = c.category_id
-- JOIN vendors v ON pr.vendor_id = v.vendor_id
-- ORDER BY c.category_name, p.product_name, pr.price;

-- 7. Average price per product
-- SELECT p.product_name, ROUND(AVG(pr.price),2) AS avg_price,
--        MIN(pr.price) AS lowest, MAX(pr.price) AS highest
-- FROM prices pr
-- JOIN products p ON pr.product_id = p.product_id
-- GROUP BY p.product_name
-- ORDER BY p.product_name;

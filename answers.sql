-- ========================================
-- E-COMMERCE STORE DATABASE MANAGEMENT SYSTEM
-- ========================================

-- 1. CREATE DATABASE
CREATE DATABASE ecommerce_db;
USE ecommerce_db;

-- ========================================
-- 2. CREATE TABLES
-- ========================================

-- CUSTOMERS TABLE
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(20) UNIQUE,
    date_registered DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- SUPPLIERS TABLE
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100),
    contact_phone VARCHAR(20),
    address VARCHAR(255)
);

-- CATEGORIES TABLE
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- PRODUCTS TABLE
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    supplier_id INT,
    date_added DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- PRODUCT-CATEGORY RELATION (Many-to-Many)
CREATE TABLE product_categories (
    product_id INT,
    category_id INT,
    PRIMARY KEY (product_id, category_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- PRODUCT IMAGES
CREATE TABLE product_images (
    image_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    image_url VARCHAR(255),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ADDRESSES TABLE
CREATE TABLE addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    street VARCHAR(100),
    city VARCHAR(50),
    country VARCHAR(50),
    postal_code VARCHAR(10),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- ORDERS TABLE
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending','Shipped','Delivered','Cancelled') DEFAULT 'Pending',
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- ORDER ITEMS
CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- PAYMENTS
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    payment_method ENUM('M-Pesa','Credit Card','PayPal','Bank Transfer'),
    amount DECIMAL(10,2),
    status ENUM('Pending','Completed','Failed') DEFAULT 'Pending',
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- CART
CREATE TABLE carts (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- CART ITEMS
CREATE TABLE cart_items (
    cart_item_id INT AUTO_INCREMENT PRIMARY KEY,
    cart_id INT,
    product_id INT,
    quantity INT NOT NULL,
    FOREIGN KEY (cart_id) REFERENCES carts(cart_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- PRODUCT REVIEWS
CREATE TABLE product_reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    customer_id INT,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    review_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- INVENTORY TRANSACTIONS
CREATE TABLE inventory_transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    transaction_type ENUM('IN','OUT'),
    quantity INT,
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- PRODUCT STOCK SUMMARY
CREATE TABLE product_stock_summary (
    product_id INT PRIMARY KEY,
    stock_quantity INT DEFAULT 0,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ========================================
-- 3. TRIGGER TO UPDATE STOCK
-- ========================================
DELIMITER //
CREATE TRIGGER update_stock_summary
AFTER INSERT ON inventory_transactions
FOR EACH ROW
BEGIN
    IF NEW.transaction_type = 'IN' THEN
        UPDATE product_stock_summary
        SET stock_quantity = stock_quantity + NEW.quantity
        WHERE product_id = NEW.product_id;
    ELSE
        UPDATE product_stock_summary
        SET stock_quantity = stock_quantity - NEW.quantity
        WHERE product_id = NEW.product_id;
    END IF;
END //
DELIMITER ;

-- ========================================
-- 4. SAMPLE DATA
-- ========================================

-- CUSTOMERS
INSERT INTO customers (first_name, last_name, email, phone_number)
VALUES 
('Victor', 'Momanyi', 'victor.momanyi@example.com', '+254798623375'),
('Cate', 'Wanjiku', 'cate.wanjiku@example.com', '+254722345678'),
('Brian', 'Otieno', 'brian.otieno@example.com', '+254715998877');

-- SUPPLIERS
INSERT INTO suppliers (supplier_name, contact_email, contact_phone, address)
VALUES 
('PharmaPlus Distributors', 'info@pharmaplus.com', '+254701123456', 'Industrial Area, Nairobi'),
('TechHub Imports', 'sales@techhub.co.ke', '+254790567890', 'Mombasa Road, Nairobi'),
('HomeDeco Supplies', 'contact@homedeco.com', '+254703987654', 'Kisumu Central');

-- CATEGORIES
INSERT INTO categories (category_name, description)
VALUES 
('Electronics', 'All electronic gadgets and accessories'),
('Health & Beauty', 'Personal care and health-related products'),
('Home & Kitchen', 'Appliances and kitchen essentials');

-- PRODUCTS
INSERT INTO products (product_name, description, price, supplier_id)
VALUES 
('Samsung Galaxy S24', 'Latest Samsung smartphone', 124999.00, 2),
('Electric Kettle 2L', '2-liter stainless steel electric kettle', 3499.00, 3),
('Vitamin C 1000mg', 'Immune support tablets', 999.00, 1),
('LG Smart TV 55-inch', '4K UHD Smart LED TV', 84999.00, 2),
('Hair Dryer Pro', 'High-performance hair dryer', 5599.00, 1);

-- PRODUCT-CATEGORIES
INSERT INTO product_categories (product_id, category_id)
VALUES 
(1,1), (2,3), (3,2), (4,1), (5,2);

-- PRODUCT IMAGES
INSERT INTO product_images (product_id, image_url)
VALUES 
(1, 'https://example.com/images/galaxy_s24.jpg'),
(4, 'https://example.com/images/lg_smarttv.jpg'),
(3, 'https://example.com/images/vitamin_c.jpg');

-- ADDRESSES
INSERT INTO addresses (customer_id, street, city, country, postal_code)
VALUES 
(1, 'Moi Avenue', 'Nairobi', 'Kenya', '00100'),
(2, 'Tom Mboya Street', 'Nakuru', 'Kenya', '20100'),
(3, 'Kisumu CBD', 'Kisumu', 'Kenya', '40100');

-- ORDERS
INSERT INTO orders (customer_id, status, total_amount)
VALUES 
(1, 'Pending', 129498.00),
(2, 'Delivered', 999.00),
(3, 'Shipped', 5599.00);

-- ORDER ITEMS
INSERT INTO order_items (order_id, product_id, quantity, price)
VALUES 
(1, 1, 1, 124999.00),
(1, 2, 1, 3499.00),
(2, 3, 1, 999.00),
(3, 5, 1, 5599.00);

-- PAYMENTS
INSERT INTO payments (order_id, payment_method, amount, status)
VALUES 
(1, 'M-Pesa', 129498.00, 'Completed'),
(2, 'Credit Card', 999.00, 'Completed'),
(3, 'M-Pesa', 5599.00, 'Pending');

-- INVENTORY TRANSACTIONS
INSERT INTO inventory_transactions (product_id, transaction_type, quantity)
VALUES 
(1, 'IN', 10),
(2, 'IN', 50),
(3, 'IN', 100),
(4, 'IN', 20),
(5, 'IN', 30),
(1, 'OUT', 2);

-- PRODUCT STOCK SUMMARY
INSERT INTO product_stock_summary (product_id, stock_quantity)
VALUES 
(1, 8), (2, 50), (3, 100), (4, 20), (5, 30);

-- REVIEWS
INSERT INTO product_reviews (product_id, customer_id, rating, comment)
VALUES 
(1, 1, 5, 'Fantastic phone! Super smooth and fast.'),
(3, 2, 4, 'Good quality vitamin C.'),
(5, 3, 5, 'Works perfectly! My wife loves it.');

-- CARTS
INSERT INTO carts (customer_id) VALUES (1), (2), (3);

-- CART ITEMS
INSERT INTO cart_items (cart_id, product_id, quantity)
VALUES 
(1, 3, 2), 
(2, 2, 1), 
(3, 4, 1);

-- ========================================
-- END OF DATABASE SCRIPT
-- ========================================

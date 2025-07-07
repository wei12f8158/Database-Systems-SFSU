-- E-Commerce Database Schema for CSC775 Project
-- Based on my Milestone 1 ERD - Weiping Wu
-- This is my database schema for the e-commerce system

-- Create the database
CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- Need to drop tables first to avoid conflicts when testing
DROP TABLE IF EXISTS ReturnRequest;
DROP TABLE IF EXISTS Invoice;
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS OrderItem;
DROP TABLE IF EXISTS `Order`;
DROP TABLE IF EXISTS WishlistItem;
DROP TABLE IF EXISTS Wishlist;
DROP TABLE IF EXISTS CartItem;
DROP TABLE IF EXISTS Cart;
DROP TABLE IF EXISTS Review;
DROP TABLE IF EXISTS Promotion;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Category;
DROP TABLE IF EXISTS SearchHistory;
DROP TABLE IF EXISTS UserRole;
DROP TABLE IF EXISTS Role;
DROP TABLE IF EXISTS UserProfile;
DROP TABLE IF EXISTS Address;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Vendor;
DROP TABLE IF EXISTS User;

-- 1. User table - main user entity from my ERD
CREATE TABLE User (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Address table - for storing user addresses
CREATE TABLE Address (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    street VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL,
    zip VARCHAR(20) NOT NULL
);

-- 3. UserProfile - weak entity that depends on User
CREATE TABLE UserProfile (
    user_id INT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    dob DATE,
    phone VARCHAR(20),
    address_id INT,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (address_id) REFERENCES Address(address_id) ON DELETE SET NULL
);

-- 4. Customer - ISA relationship with User
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    loyalty_points INT DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- 5. Vendor - also ISA relationship with User
CREATE TABLE Vendor (
    vendor_id INT PRIMARY KEY,
    shop_name VARCHAR(255) NOT NULL,
    verified BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (vendor_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- 6. Role table for user roles
CREATE TABLE Role (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);

-- 7. UserRole - many-to-many relationship table
CREATE TABLE UserRole (
    user_id INT,
    role_id INT,
    assigned_on DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES Role(role_id) ON DELETE CASCADE
);

-- 8. SearchHistory - tracks user searches
CREATE TABLE SearchHistory (
    search_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    query_string VARCHAR(500) NOT NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- 9. Category - has recursive relationship (parent-child)
CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    parent_id INT,
    FOREIGN KEY (parent_id) REFERENCES Category(category_id) ON DELETE SET NULL
);

-- 10. Product table - main product entity
CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    vendor_id INT NOT NULL,
    sku VARCHAR(100) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0,
    category_id INT,
    FOREIGN KEY (vendor_id) REFERENCES Vendor(vendor_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES Category(category_id) ON DELETE SET NULL
);

-- 11. Cart - shopping cart for customers
CREATE TABLE Cart (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE
);

-- 12. CartItem - many-to-many between cart and products
CREATE TABLE CartItem (
    cart_id INT,
    product_id INT,
    quantity INT NOT NULL DEFAULT 1,
    PRIMARY KEY (cart_id, product_id),
    FOREIGN KEY (cart_id) REFERENCES Cart(cart_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

-- 13. Wishlist - customer wishlists
CREATE TABLE Wishlist (
    wishlist_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE
);

-- 14. WishlistItem - many-to-many between wishlist and products
CREATE TABLE WishlistItem (
    wishlist_id INT,
    product_id INT,
    added_on DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (wishlist_id, product_id),
    FOREIGN KEY (wishlist_id) REFERENCES Wishlist(wishlist_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

-- 15. Promotion - vendor promotions
CREATE TABLE Promotion (
    promotion_id INT AUTO_INCREMENT PRIMARY KEY,
    vendor_id INT NOT NULL,
    discount_percent DECIMAL(5,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    FOREIGN KEY (vendor_id) REFERENCES Vendor(vendor_id) ON DELETE CASCADE
);

-- 16. Order table - customer orders
CREATE TABLE `Order` (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    status ENUM('pending', 'processing', 'shipped', 'delivered', 'cancelled') DEFAULT 'pending',
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE
);

-- 17. OrderItem - many-to-many between orders and products
CREATE TABLE OrderItem (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price_at_order DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

-- 18. Payment - payment transactions
CREATE TABLE Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNIQUE NOT NULL,
    transaction_id VARCHAR(255) UNIQUE NOT NULL,
    status ENUM('pending', 'completed', 'failed', 'refunded') DEFAULT 'pending',
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id) ON DELETE CASCADE
);

-- 19. Invoice - order invoices
CREATE TABLE Invoice (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNIQUE NOT NULL,
    billing_address TEXT NOT NULL,
    shipping_address TEXT NOT NULL,
    pdf_url VARCHAR(500),
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id) ON DELETE CASCADE
);

-- 20. ReturnRequest - product returns
CREATE TABLE ReturnRequest (
    return_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    status ENUM('pending', 'approved', 'rejected', 'completed') DEFAULT 'pending',
    comments TEXT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id) ON DELETE CASCADE
);

-- 21. Review - product reviews
CREATE TABLE Review (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

-- Adding indexes for better performance (learned this in class)
CREATE INDEX idx_user_email ON User(email);
CREATE INDEX idx_product_sku ON Product(sku);
CREATE INDEX idx_product_vendor ON Product(vendor_id);
CREATE INDEX idx_product_category ON Product(category_id);
CREATE INDEX idx_order_customer ON `Order`(customer_id);
CREATE INDEX idx_order_status ON `Order`(status);
CREATE INDEX idx_payment_order ON Payment(order_id);
CREATE INDEX idx_payment_transaction ON Payment(transaction_id);
CREATE INDEX idx_review_product ON Review(product_id);
CREATE INDEX idx_review_customer ON Review(customer_id);
CREATE INDEX idx_search_user ON SearchHistory(user_id);
CREATE INDEX idx_cart_customer ON Cart(customer_id);
CREATE INDEX idx_wishlist_customer ON Wishlist(customer_id);

-- Adding some basic data for testing
INSERT INTO Role (name) VALUES 
('admin'),
('customer'),
('vendor');

-- Adding sample categories
INSERT INTO Category (name) VALUES 
('Electronics'),
('Clothing'),
('Books');

INSERT INTO Category (name, parent_id) VALUES 
('Smartphones', 1),
('Laptops', 1),
('Men''s Clothing', 2),
('Women''s Clothing', 2);

-- Check if everything worked
SELECT 'My database schema created successfully!' AS status; 
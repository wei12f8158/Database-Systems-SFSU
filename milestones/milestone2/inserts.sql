USE ecommerce_db;

-- Clearing out old data to start fresh
DELETE FROM ReturnRequest;
DELETE FROM Invoice;
DELETE FROM Payment;
DELETE FROM OrderItem;
DELETE FROM `Order`;
DELETE FROM WishlistItem;
DELETE FROM Wishlist;
DELETE FROM CartItem;
DELETE FROM Cart;
DELETE FROM Review;
DELETE FROM Promotion;
DELETE FROM Product;
DELETE FROM SearchHistory;
DELETE FROM UserRole;
DELETE FROM UserProfile;
DELETE FROM Address;
DELETE FROM Customer;
DELETE FROM Vendor;
DELETE FROM User;

-- Reset the auto-increment counters so IDs start from 1
ALTER TABLE User AUTO_INCREMENT = 1;
ALTER TABLE Address AUTO_INCREMENT = 1;
ALTER TABLE Product AUTO_INCREMENT = 1;
ALTER TABLE `Order` AUTO_INCREMENT = 1;
ALTER TABLE Payment AUTO_INCREMENT = 1;
ALTER TABLE Invoice AUTO_INCREMENT = 1;
ALTER TABLE ReturnRequest AUTO_INCREMENT = 1;
ALTER TABLE Review AUTO_INCREMENT = 1;
ALTER TABLE Cart AUTO_INCREMENT = 1;
ALTER TABLE Wishlist AUTO_INCREMENT = 1;
ALTER TABLE Promotion AUTO_INCREMENT = 1;
ALTER TABLE SearchHistory AUTO_INCREMENT = 1;

-- Adding some test users for my demo
INSERT INTO User (email, password) VALUES 
('john.doe@email.com', 'hashed_password_123'),
('jane.smith@email.com', 'hashed_password_456'),
('mike.johnson@email.com', 'hashed_password_789'),
('sarah.wilson@email.com', 'hashed_password_101'),
('techshop@vendor.com', 'vendor_password_123'),
('fashionstore@vendor.com', 'vendor_password_456'),
('bookstore@vendor.com', 'vendor_password_789'),
('admin@ecommerce.com', 'admin_password_123');

-- Sample addresses for testing
INSERT INTO Address (street, city, state, country, zip) VALUES 
('123 Main Street', 'New York', 'NY', 'USA', '10001'),
('456 Oak Avenue', 'Los Angeles', 'CA', 'USA', '90210'),
('789 Pine Road', 'Chicago', 'IL', 'USA', '60601'),
('321 Elm Street', 'Houston', 'TX', 'USA', '77001'),
('654 Maple Drive', 'Phoenix', 'AZ', 'USA', '85001'),
('987 Cedar Lane', 'Philadelphia', 'PA', 'USA', '19101'),
('147 Birch Boulevard', 'San Antonio', 'TX', 'USA', '78201'),
('258 Spruce Court', 'San Diego', 'CA', 'USA', '92101');

-- User profiles for the users above
INSERT INTO UserProfile (user_id, full_name, dob, phone, address_id) VALUES 
(1, 'John Doe', '1990-03-15', '555-123-4567', 1),
(2, 'Jane Smith', '1985-07-22', '555-234-5678', 2),
(3, 'Mike Johnson', '1992-11-08', '555-345-6789', 3),
(4, 'Sarah Wilson', '1988-04-30', '555-456-7890', 4);

-- Making some users customers
INSERT INTO Customer (customer_id, loyalty_points) VALUES 
(1, 150),
(2, 75),
(3, 200),
(4, 50);

-- Making some users vendors
INSERT INTO Vendor (vendor_id, shop_name, verified) VALUES 
(5, 'Tech Gadgets Pro', TRUE),
(6, 'Fashion Forward', TRUE),
(7, 'Book Haven', TRUE);

-- Assigning roles to users
INSERT INTO UserRole (user_id, role_id, assigned_on) VALUES 
(1, 2, '2024-01-15'), -- John as customer
(2, 2, '2024-01-16'), -- Jane as customer
(3, 2, '2024-01-17'), -- Mike as customer
(4, 2, '2024-01-18'), -- Sarah as customer
(5, 3, '2024-01-10'), -- Tech shop as vendor
(6, 3, '2024-01-11'), -- Fashion store as vendor
(7, 3, '2024-01-12'), -- Bookstore as vendor
(8, 1, '2024-01-01'); -- Admin as admin

-- Adding some products for testing
INSERT INTO Product (vendor_id, sku, name, price, stock, category_id) VALUES 
-- Electronics from Tech Gadgets Pro
(5, 'PHONE001', 'iPhone 15 Pro', 1199.99, 25, 4),
(5, 'PHONE002', 'Samsung Galaxy S24', 999.99, 20, 4),
(5, 'LAPTOP001', 'MacBook Pro 16"', 2499.99, 10, 5),
(5, 'LAPTOP002', 'Dell XPS 15', 1899.99, 15, 5),
(5, 'TABLET001', 'iPad Pro 12.9"', 1099.99, 12, 4),
-- Clothing from Fashion Forward
(6, 'SHIRT001', 'Men''s Cotton T-Shirt', 29.99, 100, 6),
(6, 'SHIRT002', 'Women''s Blouse', 49.99, 75, 7),
(6, 'PANTS001', 'Men''s Jeans', 79.99, 50, 6),
(6, 'DRESS001', 'Women''s Summer Dress', 89.99, 30, 7),
-- Books from Book Haven
(7, 'BOOK001', 'The Great Gatsby', 12.99, 200, 3),
(7, 'BOOK002', 'To Kill a Mockingbird', 14.99, 150, 3),
(7, 'BOOK003', '1984', 11.99, 180, 3);

-- Some search history data
INSERT INTO SearchHistory (user_id, query_string) VALUES 
(1, 'iPhone 15'),
(1, 'laptop deals'),
(2, 'women''s clothing'),
(2, 'summer dress'),
(3, 'books fiction'),
(4, 'tech gadgets');

-- Creating shopping carts for customers
INSERT INTO Cart (customer_id) VALUES 
(1), (2), (3), (4);

-- Adding items to carts
INSERT INTO CartItem (cart_id, product_id, quantity) VALUES 
(1, 1, 1), -- John has iPhone 15 Pro in cart
(1, 3, 1), -- John also has MacBook Pro in cart
(2, 7, 2), -- Jane has 2 blouses in cart
(3, 10, 3), -- Mike has 3 books in cart
(4, 5, 1); -- Sarah has iPad Pro in cart

-- Creating wishlists
INSERT INTO Wishlist (customer_id) VALUES 
(1), (2), (3), (4);

-- Adding items to wishlists
INSERT INTO WishlistItem (wishlist_id, product_id, added_on) VALUES 
(1, 2, '2024-01-20'), -- John wishes for Samsung Galaxy
(2, 8, '2024-01-21'), -- Jane wishes for jeans
(3, 11, '2024-01-22'), -- Mike wishes for To Kill a Mockingbird
(4, 4, '2024-01-23'); -- Sarah wishes for Dell XPS

-- Adding some promotions
INSERT INTO Promotion (vendor_id, discount_percent, start_date, end_date) VALUES 
(5, 15.00, '2024-01-01', '2024-01-31'), -- Tech shop 15% off
(6, 20.00, '2024-01-15', '2024-02-15'), -- Fashion store 20% off
(7, 10.00, '2024-01-10', '2024-01-25'); -- Bookstore 10% off

-- Creating some orders
INSERT INTO `Order` (customer_id, total_amount, status, order_date) VALUES 
(1, 3699.98, 'delivered', '2024-01-05 10:30:00'),
(2, 99.98, 'shipped', '2024-01-10 14:15:00'),
(3, 38.97, 'processing', '2024-01-15 09:45:00'),
(4, 1099.99, 'pending', '2024-01-20 16:20:00');

-- Adding items to orders
INSERT INTO OrderItem (order_id, product_id, quantity, price_at_order) VALUES 
(1, 1, 1, 1199.99), -- John's order: iPhone 15 Pro
(1, 3, 1, 2499.99), -- John's order: MacBook Pro
(2, 7, 2, 49.99),   -- Jane's order: 2 blouses
(3, 10, 3, 12.99),  -- Mike's order: 3 books
(4, 5, 1, 1099.99); -- Sarah's order: iPad Pro

-- Adding payment records
INSERT INTO Payment (order_id, transaction_id, status, timestamp) VALUES 
(1, 'TXN001234567', 'completed', '2024-01-05 10:35:00'),
(2, 'TXN001234568', 'completed', '2024-01-10 14:20:00'),
(3, 'TXN001234569', 'pending', '2024-01-15 09:50:00'),
(4, 'TXN001234570', 'pending', '2024-01-20 16:25:00');

-- Creating invoices
INSERT INTO Invoice (order_id, billing_address, shipping_address, pdf_url) VALUES 
(1, '123 Main Street, New York, NY 10001', '123 Main Street, New York, NY 10001', 'https://example.com/invoices/inv001.pdf'),
(2, '456 Oak Avenue, Los Angeles, CA 90210', '456 Oak Avenue, Los Angeles, CA 90210', 'https://example.com/invoices/inv002.pdf'),
(3, '789 Pine Road, Chicago, IL 60601', '789 Pine Road, Chicago, IL 60601', 'https://example.com/invoices/inv003.pdf');

-- Adding some return requests
INSERT INTO ReturnRequest (order_id, status, comments, submitted_at) VALUES 
(2, 'pending', 'Wrong size received', '2024-01-12 10:00:00'),
(3, 'approved', 'Book arrived damaged', '2024-01-16 15:30:00');

-- Adding product reviews
INSERT INTO Review (customer_id, product_id, rating, comment, created_at) VALUES 
(1, 1, 5, 'Excellent phone! Great camera and performance.', '2024-01-08 12:00:00'),
(1, 3, 4, 'Great laptop, but expensive.', '2024-01-08 12:30:00'),
(2, 7, 3, 'Nice blouse but runs small.', '2024-01-12 14:00:00'),
(3, 10, 5, 'Amazing book! Highly recommend.', '2024-01-16 16:00:00'),
(4, 5, 4, 'Good tablet, perfect for work.', '2024-01-22 11:00:00');

-- Check if all the data was inserted correctly
SELECT 'Data insertion completed successfully!' AS status;
SELECT COUNT(*) AS total_users FROM User;
SELECT COUNT(*) AS total_products FROM Product;
SELECT COUNT(*) AS total_orders FROM `Order`;
SELECT COUNT(*) AS total_reviews FROM Review; 
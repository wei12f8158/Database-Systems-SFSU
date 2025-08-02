-- E-commerce Database Business Requirements
-- CSC775 Milestone 3
-- My implementation of business requirements for the online store

USE ecommerce_db;

-- Drop existing objects to avoid conflicts
DROP TRIGGER IF EXISTS check_inventory_after_order;
DROP TRIGGER IF EXISTS validate_order_status_transition;
DROP TRIGGER IF EXISTS award_loyalty_points;
DROP TRIGGER IF EXISTS monitor_pricing_factors;
DROP TRIGGER IF EXISTS validate_return_request;
DROP TRIGGER IF EXISTS validate_review_submission;
DROP TRIGGER IF EXISTS order_status_notification;

DROP FUNCTION IF EXISTS IsLowStock;
DROP FUNCTION IF EXISTS CalculateShippingCost;
DROP FUNCTION IF EXISTS DetermineCustomerSegment;
DROP FUNCTION IF EXISTS CalculateCustomerLTV;
DROP FUNCTION IF EXISTS ForecastMonthlyRevenue;

DROP PROCEDURE IF EXISTS RedeemLoyaltyPoints;
DROP PROCEDURE IF EXISTS ProcessReturn;
DROP PROCEDURE IF EXISTS GenerateDailySalesReport;
DROP PROCEDURE IF EXISTS ProcessPayment;
DROP PROCEDURE IF EXISTS UpdateVIPLevels;
DROP PROCEDURE IF EXISTS CalculateChurnRisk;
DROP PROCEDURE IF EXISTS CalculateInventoryForecast;

DROP VIEW IF EXISTS LowStockProducts;
DROP VIEW IF EXISTS SalesDashboard;
DROP VIEW IF EXISTS MonthlySalesAnalytics;
DROP VIEW IF EXISTS ProductPerformanceRanking;

-- Create some tables we'll need
CREATE TABLE IF NOT EXISTS LowStockAlert (
    alert_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    current_stock INT,
    threshold INT,
    alert_date DATETIME,
    status VARCHAR(20),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

CREATE TABLE IF NOT EXISTS OrderStatusLog (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    old_status VARCHAR(50),
    new_status VARCHAR(50),
    change_date DATETIME,
    changed_by VARCHAR(100),
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id)
);

CREATE TABLE IF NOT EXISTS LoyaltyPoints (
    points_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    points_earned INT DEFAULT 0,
    points_redeemed INT DEFAULT 0,
    transaction_date DATETIME,
    expiration_date DATE,
    order_id INT,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id)
);

CREATE TABLE IF NOT EXISTS PriceHistory (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    change_date DATETIME,
    reason VARCHAR(100),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

CREATE TABLE IF NOT EXISTS `Return` (
    return_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    customer_id INT,
    return_amount DECIMAL(10,2),
    reason TEXT,
    return_date DATETIME,
    status VARCHAR(20),
    refund_amount DECIMAL(10,2),
    restocking_fee DECIMAL(10,2),
    processed_date DATETIME,
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE IF NOT EXISTS ReturnItem (
    return_item_id INT AUTO_INCREMENT PRIMARY KEY,
    return_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (return_id) REFERENCES `Return`(return_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

CREATE TABLE IF NOT EXISTS Refund (
    refund_id INT AUTO_INCREMENT PRIMARY KEY,
    return_id INT,
    payment_id INT,
    amount DECIMAL(10,2),
    refund_method VARCHAR(50),
    refund_date DATETIME,
    status VARCHAR(20),
    FOREIGN KEY (return_id) REFERENCES `Return`(return_id),
    FOREIGN KEY (payment_id) REFERENCES Payment(payment_id)
);

CREATE TABLE IF NOT EXISTS SalesReport (
    report_id INT AUTO_INCREMENT PRIMARY KEY,
    report_date DATE,
    report_type VARCHAR(20),
    total_revenue DECIMAL(12,2),
    total_orders INT,
    avg_order_value DECIMAL(10,2),
    top_product VARCHAR(255),
    generated_at DATETIME
);

CREATE TABLE IF NOT EXISTS PaymentLog (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    payment_id INT,
    action VARCHAR(50),
    status VARCHAR(50),
    log_date DATETIME,
    details TEXT,
    FOREIGN KEY (payment_id) REFERENCES Payment(payment_id)
);

-- Business Requirement 1: Inventory Management
-- Purpose: Track low stock and alert when products need restocking
-- Challenge: Need to monitor inventory in real-time without slowing down orders

DELIMITER $$

-- Trigger to check stock after order
CREATE TRIGGER check_inventory_after_order
AFTER INSERT ON OrderItem
FOR EACH ROW
BEGIN
    DECLARE current_stock INT;
    DECLARE min_threshold INT;
    
    SELECT stock_quantity, COALESCE(minimum_stock_threshold, 10) 
    INTO current_stock, min_threshold
    FROM Product 
    WHERE product_id = NEW.product_id;
    
    IF current_stock <= min_threshold THEN
        INSERT INTO LowStockAlert (product_id, current_stock, threshold, alert_date, status)
        VALUES (NEW.product_id, current_stock, min_threshold, NOW(), 'ACTIVE');
    END IF;
END$$

-- Function to check if low stock
CREATE FUNCTION IsLowStock(p_product_id INT)
RETURNS BOOLEAN
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE current_stock INT;
    DECLARE min_threshold INT;

    SELECT stock_quantity, COALESCE(minimum_stock_threshold, 10)
    INTO current_stock, min_threshold
    FROM Product
    WHERE product_id = p_product_id;

    RETURN current_stock <= min_threshold;
END$$

DELIMITER ;

-- View for low stock products
CREATE VIEW LowStockProducts AS
SELECT 
    p.product_id,
    p.name AS product_name,
    p.stock_quantity,
    COALESCE(p.minimum_stock_threshold, 10) AS minimum_stock_threshold,
    c.name AS category_name
FROM Product p
JOIN Category c ON p.category_id = c.category_id
WHERE p.stock_quantity <= COALESCE(p.minimum_stock_threshold, 10)
ORDER BY p.stock_quantity ASC;

-- Business Requirement 2: Order Status Tracking
-- Purpose: Keep track of order status changes and validate transitions
-- Challenge: Need to ensure valid status changes and log everything

DELIMITER $$

CREATE TRIGGER validate_order_status_transition
BEFORE UPDATE ON `Order`
FOR EACH ROW
BEGIN
    DECLARE valid_transition BOOLEAN DEFAULT FALSE;
    
    -- Basic validation - can't go backwards
    CASE UPPER(OLD.status)
        WHEN 'PENDING' THEN
            IF UPPER(NEW.status) IN ('CONFIRMED', 'CANCELLED') THEN
                SET valid_transition = TRUE;
            END IF;
        WHEN 'CONFIRMED' THEN
            IF UPPER(NEW.status) IN ('PROCESSING', 'CANCELLED') THEN
                SET valid_transition = TRUE;
            END IF;
        WHEN 'PROCESSING' THEN
            IF UPPER(NEW.status) IN ('SHIPPED', 'CANCELLED') THEN
                SET valid_transition = TRUE;
            END IF;
        WHEN 'SHIPPED' THEN
            IF UPPER(NEW.status) IN ('DELIVERED', 'RETURNED') THEN
                SET valid_transition = TRUE;
            END IF;
        WHEN 'DELIVERED' THEN
            IF UPPER(NEW.status) IN ('COMPLETED', 'RETURNED') THEN
                SET valid_transition = TRUE;
            END IF;
        ELSE
            SET valid_transition = TRUE;
    END CASE;
    
    IF NOT valid_transition THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid status transition';
    END IF;
    
    -- Log the change
    INSERT INTO OrderStatusLog (order_id, old_status, new_status, change_date, changed_by)
    VALUES (NEW.order_id, OLD.status, NEW.status, NOW(), 'SYSTEM');
END$$

DELIMITER ;

-- Business Requirement 3: Loyalty Points System
-- Purpose: Award points to customers and let them redeem for discounts
-- Challenge: Need to handle point expiration and prevent fraud

DELIMITER $$

CREATE TRIGGER award_loyalty_points
AFTER UPDATE ON `Order`
FOR EACH ROW
BEGIN
    DECLARE points_earned INT DEFAULT 0;
    
    IF UPPER(NEW.status) = 'COMPLETED' AND UPPER(OLD.status) != 'COMPLETED' THEN
        SELECT COALESCE(SUM(oi.quantity * oi.unit_price), 0) INTO points_earned
        FROM OrderItem oi
        WHERE oi.order_id = NEW.order_id;
        
        IF points_earned > 0 THEN
            INSERT INTO LoyaltyPoints (customer_id, points_earned, transaction_date, expiration_date, order_id)
            VALUES (NEW.customer_id, points_earned, NOW(), DATE_ADD(NOW(), INTERVAL 12 MONTH), NEW.order_id);
        END IF;
    END IF;
END$$

CREATE PROCEDURE RedeemLoyaltyPoints(
    IN p_customer_id INT,
    IN p_points_to_redeem INT,
    IN p_order_id INT
)
BEGIN
    DECLARE available_points INT;
    
    SELECT COALESCE(loyalty_points, 0) INTO available_points
    FROM Customer
    WHERE customer_id = p_customer_id;
    
    IF available_points < p_points_to_redeem THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough points';
    END IF;
    
    UPDATE Customer 
    SET loyalty_points = loyalty_points - p_points_to_redeem
    WHERE customer_id = p_customer_id;
    
    INSERT INTO LoyaltyPoints (customer_id, points_redeemed, transaction_date, order_id)
    VALUES (p_customer_id, p_points_to_redeem, NOW(), p_order_id);
END$$

DELIMITER ;

-- Business Requirement 4: Dynamic Pricing
-- Purpose: Adjust prices based on demand and inventory
-- Challenge: Need to balance profit with customer satisfaction

DELIMITER $$

CREATE TRIGGER monitor_pricing_factors
AFTER INSERT ON OrderItem
FOR EACH ROW
BEGIN
    DECLARE demand_count INT;
    DECLARE current_stock INT;
    DECLARE initial_stock INT;
    
    -- Count recent orders
    SELECT COUNT(DISTINCT oi.order_id) INTO demand_count
    FROM OrderItem oi
    JOIN `Order` o ON oi.order_id = o.order_id
    WHERE oi.product_id = NEW.product_id
    AND o.order_date >= DATE_SUB(NOW(), INTERVAL 7 DAY);
    
    SELECT stock_quantity, COALESCE(initial_stock_quantity, 100) 
    INTO current_stock, initial_stock
    FROM Product 
    WHERE product_id = NEW.product_id;
    
    -- Increase price if high demand and low stock
    IF demand_count > 10 AND (current_stock / initial_stock) < 0.2 THEN
    UPDATE Product 
        SET price = price * 1.1
        WHERE product_id = NEW.product_id;
    
    INSERT INTO PriceHistory (product_id, old_price, new_price, change_date, reason)
        VALUES (NEW.product_id, price * 0.909, price, NOW(), 'HIGH_DEMAND');
    END IF;
END$$

DELIMITER ;

-- Business Requirement 5: Return Processing
-- Purpose: Handle product returns and calculate refunds
-- Challenge: Need to validate returns and handle partial refunds

DELIMITER $$

CREATE TRIGGER validate_return_request
BEFORE INSERT ON `Return`
FOR EACH ROW
BEGIN
    DECLARE delivery_date DATE;
    
    SELECT delivery_date INTO delivery_date
    FROM `Order`
    WHERE order_id = NEW.order_id;
    
    IF delivery_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot return undelivered order';
    END IF;
    
    SET NEW.return_date = NOW();
    SET NEW.status = 'PENDING';
END$$

CREATE PROCEDURE ProcessReturn(
    IN p_return_id INT,
    IN p_refund_method VARCHAR(50)
)
BEGIN
    DECLARE return_total DECIMAL(10,2);
    DECLARE refund_amount DECIMAL(10,2);
    
    SELECT return_amount INTO return_total
    FROM `Return`
    WHERE return_id = p_return_id;
    
    -- 10% restocking fee
    SET refund_amount = return_total * 0.9;
    
    UPDATE `Return` 
    SET status = 'APPROVED',
        refund_amount = refund_amount,
        processed_date = NOW()
    WHERE return_id = p_return_id;
    
            INSERT INTO Refund (return_id, amount, refund_method, refund_date, status)
    VALUES (p_return_id, refund_amount, p_refund_method, NOW(), 'PROCESSED');
END$$

DELIMITER ;

-- Business Requirement 6: Sales Analytics
-- Purpose: Generate reports for business decisions
-- Challenge: Need to handle large amounts of data efficiently

DELIMITER $$

CREATE PROCEDURE GenerateDailySalesReport(IN p_report_date DATE)
BEGIN
    DECLARE total_revenue DECIMAL(12,2);
    DECLARE total_orders INT;
    DECLARE avg_order_value DECIMAL(10,2);
    
    SELECT 
        COALESCE(SUM(total_amount), 0),
        COUNT(order_id),
        COALESCE(AVG(total_amount), 0)
    INTO total_revenue, total_orders, avg_order_value
    FROM `Order`
    WHERE DATE(order_date) = p_report_date
    AND status IN ('COMPLETED', 'DELIVERED');
    
    INSERT INTO SalesReport (
        report_date, report_type, total_revenue, total_orders, avg_order_value, generated_at
    ) VALUES (
        p_report_date, 'DAILY', total_revenue, total_orders, avg_order_value, NOW()
    );
END$$

DELIMITER ;

-- View for sales dashboard
CREATE VIEW SalesDashboard AS
SELECT 
    DATE(order_date) AS sale_date,
    COUNT(order_id) AS daily_orders,
    SUM(total_amount) AS daily_revenue,
    AVG(total_amount) AS avg_order_value
FROM `Order`
WHERE order_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)
AND status IN ('COMPLETED', 'DELIVERED')
GROUP BY DATE(order_date)
ORDER BY sale_date DESC;

-- Business Requirement 7: Review Management
-- Purpose: Validate reviews and prevent spam
-- Challenge: Need to ensure only verified purchasers can review

DELIMITER $$

CREATE TRIGGER validate_review_submission
BEFORE INSERT ON Review
FOR EACH ROW
BEGIN
    DECLARE purchase_exists INT;
    DECLARE existing_review INT;
    
    -- Check if customer bought the product
    SELECT COUNT(*) INTO purchase_exists
    FROM `Order` o
    JOIN OrderItem oi ON o.order_id = oi.order_id
    WHERE o.customer_id = NEW.customer_id
    AND oi.product_id = NEW.product_id
    AND o.status IN ('COMPLETED', 'DELIVERED');
    
    IF purchase_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Must purchase product to review';
    END IF;
    
    -- Check for duplicate reviews
    SELECT COUNT(*) INTO existing_review
    FROM Review
    WHERE customer_id = NEW.customer_id
    AND product_id = NEW.product_id;
    
    IF existing_review > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Already reviewed this product';
    END IF;
END$$

DELIMITER ;

-- Business Requirement 8: Shipping Cost Calculation
-- Purpose: Calculate shipping costs based on weight and method
-- Challenge: Need to handle different shipping zones and methods

DELIMITER $$

CREATE FUNCTION CalculateShippingCost(
    p_order_id INT,
    p_shipping_method VARCHAR(50)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total_weight DECIMAL(8,2) DEFAULT 0;
    DECLARE base_cost DECIMAL(10,2);
    DECLARE order_total DECIMAL(10,2);
    
    -- Estimate weight (assuming 1 unit = 1 lb)
    SELECT COALESCE(SUM(oi.quantity), 0), total_amount
    INTO total_weight, order_total
    FROM OrderItem oi
    JOIN `Order` o ON oi.order_id = o.order_id
    WHERE oi.order_id = p_order_id;
    
    -- Free shipping over $50
    IF order_total >= 50 THEN
        RETURN 0.00;
    END IF;
    
    -- Base shipping cost
    IF total_weight <= 5 THEN
        SET base_cost = 5.00;
    ELSE
        SET base_cost = 5.00 + ((total_weight - 5) * 1.00);
    END IF;
    
    -- Apply method multiplier
    RETURN base_cost * 
        CASE 
            WHEN p_shipping_method = 'STANDARD' THEN 1.0
            WHEN p_shipping_method = 'EXPRESS' THEN 1.5
            WHEN p_shipping_method = 'OVERNIGHT' THEN 2.5
            ELSE 1.0
        END;
END$$

DELIMITER ;

-- Business Requirement 9: Customer Segmentation
-- Purpose: Categorize customers based on spending patterns
-- Challenge: Need to handle edge cases and update segments regularly

DELIMITER $$

CREATE FUNCTION DetermineCustomerSegment(p_customer_id INT)
RETURNS VARCHAR(20)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total_spent DECIMAL(12,2) DEFAULT 0;
    DECLARE total_orders INT DEFAULT 0;
    
    SELECT 
        COALESCE(SUM(total_amount), 0),
        COUNT(order_id)
    INTO total_spent, total_orders
    FROM `Order`
    WHERE customer_id = p_customer_id
    AND status IN ('COMPLETED', 'DELIVERED');
    
    IF total_spent >= 1000 OR total_orders >= 10 THEN
        RETURN 'VIP';
    ELSEIF total_spent >= 500 OR total_orders >= 5 THEN
        RETURN 'REGULAR';
    ELSEIF total_spent >= 100 OR total_orders >= 2 THEN
        RETURN 'OCCASIONAL';
    ELSE
        RETURN 'NEW';
    END IF;
END$$

DELIMITER ;

-- Business Requirement 10: Payment Processing
-- Purpose: Process payments and handle failures
-- Challenge: Need to ensure security and handle edge cases

DELIMITER $$

CREATE PROCEDURE ProcessPayment(
    IN p_order_id INT,
    IN p_payment_method VARCHAR(50),
    IN p_amount DECIMAL(10,2),
    OUT p_payment_id INT,
    OUT p_status VARCHAR(50)
)
BEGIN
    DECLARE payment_status VARCHAR(50);
    
    -- Simulate payment processing (95% success rate)
    SET payment_status = CASE 
        WHEN RAND() > 0.05 THEN 'completed'
        ELSE 'failed'
    END;
    
    INSERT INTO Payment (order_id, transaction_id, status)
    VALUES (p_order_id, CONCAT('TXN_', p_order_id, '_', UNIX_TIMESTAMP()), payment_status);
    
    SET p_payment_id = LAST_INSERT_ID();
    SET p_status = payment_status;
    
    IF payment_status = 'completed' THEN
        UPDATE `Order` SET status = 'processing' WHERE order_id = p_order_id;
        END IF;
        
    -- Log the transaction
    INSERT INTO PaymentLog (payment_id, action, status, log_date, details)
    VALUES (p_payment_id, 'PAYMENT_PROCESSED', payment_status, NOW(), CONCAT('Amount: $', p_amount));
END$$

DELIMITER ;

-- Extra Credit: VIP Customer Management
-- TODO: Need to test this with real data

CREATE TABLE IF NOT EXISTS CustomerVIP (
    customer_id INT PRIMARY KEY,
    vip_level ENUM('Bronze', 'Silver', 'Gold', 'Platinum') DEFAULT 'Bronze',
    points_balance INT DEFAULT 0,
    last_updated DATETIME DEFAULT NOW(),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

DELIMITER $$
CREATE PROCEDURE UpdateVIPLevels()
BEGIN
    INSERT INTO CustomerVIP (customer_id, vip_level, points_balance)
    SELECT 
        c.customer_id,
        CASE
            WHEN total_spent > 5000 THEN 'Platinum'
            WHEN total_spent > 2000 THEN 'Gold'
            WHEN total_spent > 1000 THEN 'Silver'
            ELSE 'Bronze'
        END,
        COALESCE(c.loyalty_points, 0)
    FROM Customer c
    LEFT JOIN (
        SELECT customer_id, SUM(total_amount) AS total_spent
        FROM `Order`
        WHERE status IN ('completed', 'delivered')
        GROUP BY customer_id
    ) o ON c.customer_id = o.customer_id
    ON DUPLICATE KEY UPDATE
        vip_level = VALUES(vip_level),
        points_balance = VALUES(points_balance),
        last_updated = NOW();
END$$
DELIMITER ;

-- Industry-grade features for extra credit

-- Customer Lifetime Value calculation
DELIMITER $$
CREATE FUNCTION CalculateCustomerLTV(p_customer_id INT)
RETURNS DECIMAL(12,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total_spent DECIMAL(12,2);
    DECLARE avg_order_value DECIMAL(10,2);
    DECLARE order_frequency DECIMAL(5,2);
    DECLARE customer_age_days INT;
    DECLARE ltv DECIMAL(12,2);
    
    SELECT 
        COALESCE(SUM(total_amount), 0),
        COALESCE(AVG(total_amount), 0),
        COUNT(order_id),
        DATEDIFF(CURDATE(), MIN(order_date))
    INTO total_spent, avg_order_value, order_frequency, customer_age_days
    FROM `Order`
    WHERE customer_id = p_customer_id
    AND status IN ('completed', 'delivered');
    
    -- Simple LTV formula: past spending + projected future value
    IF customer_age_days > 0 THEN
        SET ltv = total_spent + (avg_order_value * order_frequency * 2); -- 2 year projection
    ELSE
        SET ltv = total_spent;
    END IF;
    
    RETURN ltv;
END$$
DELIMITER ;

-- Monthly sales analytics view
CREATE VIEW MonthlySalesAnalytics AS
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(order_id) AS order_count,
    SUM(total_amount) AS total_sales,
    AVG(total_amount) AS avg_order_value,
    COUNT(DISTINCT customer_id) AS unique_customers,
    CASE 
        WHEN COUNT(DISTINCT customer_id) > 0 THEN SUM(total_amount) / COUNT(DISTINCT customer_id)
        ELSE 0 
    END AS revenue_per_customer
    FROM `Order`
WHERE status IN ('completed', 'delivered')
GROUP BY month
ORDER BY month DESC;
    
-- Product performance ranking with revenue analysis
CREATE VIEW ProductPerformanceRanking AS
SELECT
    p.product_id,
    p.name,
    p.price,
    COUNT(oi.order_id) AS times_ordered,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    AVG(r.rating) AS avg_rating,
    COUNT(r.review_id) AS review_count,
    CASE 
        WHEN (SELECT SUM(total_amount) FROM `Order` WHERE status IN ('completed', 'delivered')) > 0 
        THEN ROUND((SUM(oi.quantity * oi.unit_price) / (SELECT SUM(total_amount) FROM `Order` WHERE status IN ('completed', 'delivered'))) * 100, 2)
        ELSE 0 
    END AS revenue_percentage
FROM Product p
LEFT JOIN OrderItem oi ON p.product_id = oi.product_id
LEFT JOIN `Order` o ON oi.order_id = o.order_id AND o.status IN ('completed', 'delivered')
LEFT JOIN Review r ON p.product_id = r.product_id
GROUP BY p.product_id, p.name, p.price
ORDER BY total_revenue DESC;
    
-- Customer churn prediction (simplified)
CREATE TABLE IF NOT EXISTS CustomerChurnRisk (
    customer_id INT PRIMARY KEY,
    risk_level ENUM('Low', 'Medium', 'High') DEFAULT 'Low',
    last_order_date DATE,
    days_since_last_order INT,
    total_orders INT,
    total_spent DECIMAL(12,2),
    calculated_date DATETIME DEFAULT NOW(),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

DELIMITER $$
CREATE PROCEDURE CalculateChurnRisk()
BEGIN
    INSERT INTO CustomerChurnRisk (customer_id, risk_level, last_order_date, days_since_last_order, total_orders, total_spent)
    SELECT 
        c.customer_id,
        CASE
            WHEN DATEDIFF(CURDATE(), MAX(o.order_date)) > 180 THEN 'High'
            WHEN DATEDIFF(CURDATE(), MAX(o.order_date)) > 90 THEN 'Medium'
            ELSE 'Low'
        END,
        MAX(o.order_date),
        DATEDIFF(CURDATE(), MAX(o.order_date)),
        COUNT(o.order_id),
        COALESCE(SUM(o.total_amount), 0)
    FROM Customer c
    LEFT JOIN `Order` o ON c.customer_id = o.customer_id AND o.status IN ('completed', 'delivered')
    GROUP BY c.customer_id
    ON DUPLICATE KEY UPDATE
        risk_level = VALUES(risk_level),
        last_order_date = VALUES(last_order_date),
        days_since_last_order = VALUES(days_since_last_order),
        total_orders = VALUES(total_orders),
        total_spent = VALUES(total_spent),
        calculated_date = NOW();
END$$
DELIMITER ;
    
-- Email notification system for order status changes
CREATE TABLE IF NOT EXISTS EmailNotifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    notification_type VARCHAR(50),
    subject VARCHAR(255),
    message TEXT,
    sent_date DATETIME DEFAULT NOW(),
    status VARCHAR(20) DEFAULT 'PENDING',
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

DELIMITER $$
CREATE TRIGGER order_status_notification
AFTER UPDATE ON `Order`
FOR EACH ROW
BEGIN
    IF NEW.status != OLD.status THEN
        INSERT INTO EmailNotifications (customer_id, notification_type, subject, message)
        VALUES (
            NEW.customer_id,
            'ORDER_STATUS',
            CONCAT('Order #', NEW.order_id, ' Status Update'),
            CONCAT('Your order status has been updated to: ', NEW.status)
        );
    END IF;
END$$
DELIMITER ;

-- Inventory forecasting (basic implementation)
CREATE TABLE IF NOT EXISTS InventoryForecast (
    product_id INT PRIMARY KEY,
    current_stock INT,
    daily_demand_avg DECIMAL(8,2),
    days_until_stockout INT,
    recommended_reorder_quantity INT,
    last_calculated DATETIME DEFAULT NOW(),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

DELIMITER $$
CREATE PROCEDURE CalculateInventoryForecast()
BEGIN
    INSERT INTO InventoryForecast (product_id, current_stock, daily_demand_avg, days_until_stockout, recommended_reorder_quantity)
    SELECT 
        p.product_id,
        p.stock_quantity,
        COALESCE(AVG(daily_orders), 0) AS daily_demand_avg,
        CASE 
            WHEN COALESCE(AVG(daily_orders), 0) > 0 THEN FLOOR(p.stock_quantity / AVG(daily_orders))
            ELSE 999
        END AS days_until_stockout,
        CASE 
            WHEN COALESCE(AVG(daily_orders), 0) > 0 THEN GREATEST(10, AVG(daily_orders) * 30)
            ELSE 50
        END AS recommended_reorder_quantity
    FROM Product p
    LEFT JOIN (
        SELECT 
            oi.product_id,
            DATE(o.order_date) AS order_date,
            SUM(oi.quantity) AS daily_orders
        FROM OrderItem oi
        JOIN `Order` o ON oi.order_id = o.order_id
        WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        AND o.status IN ('completed', 'delivered')
        GROUP BY oi.product_id, DATE(o.order_date)
    ) daily_stats ON p.product_id = daily_stats.product_id
    GROUP BY p.product_id, p.stock_quantity
    ON DUPLICATE KEY UPDATE
        current_stock = VALUES(current_stock),
        daily_demand_avg = VALUES(daily_demand_avg),
        days_until_stockout = VALUES(days_until_stockout),
        recommended_reorder_quantity = VALUES(recommended_reorder_quantity),
        last_calculated = NOW();
END$$
DELIMITER ;

-- Revenue forecasting function
DELIMITER $$
CREATE FUNCTION ForecastMonthlyRevenue(p_months_ahead INT)
RETURNS DECIMAL(12,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE avg_monthly_revenue DECIMAL(12,2);
    DECLARE growth_rate DECIMAL(5,2) DEFAULT 1.05; -- 5% monthly growth assumption
    DECLARE forecasted_revenue DECIMAL(12,2);
    
    -- Calculate average monthly revenue from last 6 months
    SELECT COALESCE(AVG(monthly_revenue), 0) INTO avg_monthly_revenue
    FROM (
        SELECT 
            DATE_FORMAT(order_date, '%Y-%m') AS month,
            SUM(total_amount) AS monthly_revenue
        FROM `Order`
        WHERE order_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
        AND status IN ('completed', 'delivered')
        GROUP BY DATE_FORMAT(order_date, '%Y-%m')
    ) monthly_data;
    
    -- Apply growth rate for future months
    SET forecasted_revenue = avg_monthly_revenue * POWER(growth_rate, p_months_ahead);
    
    RETURN forecasted_revenue;
END$$
DELIMITER ;

-- Test the implementations
-- Note: Some of these might fail if data doesn't exist, but that's normal

CALL GenerateDailySalesReport(CURDATE());

SELECT product_id, name, IsLowStock(product_id) AS is_low_stock
FROM Product 
WHERE product_id IN (1, 2, 3);

SELECT * FROM LowStockProducts;
SELECT * FROM SalesDashboard LIMIT 5;

-- Test VIP system
CALL UpdateVIPLevels();
SELECT * FROM CustomerVIP LIMIT 5;

-- Test industry-grade features
SELECT customer_id, name, CalculateCustomerLTV(customer_id) AS lifetime_value
FROM Customer
ORDER BY lifetime_value DESC
LIMIT 5;

SELECT * FROM MonthlySalesAnalytics LIMIT 3;
SELECT * FROM ProductPerformanceRanking LIMIT 5;

-- Test churn prediction
CALL CalculateChurnRisk();
SELECT * FROM CustomerChurnRisk WHERE risk_level = 'High' LIMIT 5;

-- Test inventory forecasting
CALL CalculateInventoryForecast();
SELECT * FROM InventoryForecast WHERE days_until_stockout < 30 LIMIT 5;

-- Test revenue forecasting
SELECT ForecastMonthlyRevenue(1) AS next_month_forecast,
       ForecastMonthlyRevenue(3) AS three_months_forecast,
       ForecastMonthlyRevenue(6) AS six_months_forecast; 
-- ============================================================================
-- Go Flight - MySQL Database Schema
-- Database: go_flight
-- Version: 1.0
-- Created: 2025-12-15
-- Purpose: Flight Booking & Reservation System
-- ============================================================================

-- Drop existing database (optional)
-- DROP DATABASE IF EXISTS go_flight;

-- Create database
CREATE DATABASE IF NOT EXISTS go_flight;
USE go_flight;

-- Set default charset
ALTER DATABASE go_flight CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ============================================================================
-- 1. USERS TABLE
-- ============================================================================
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    birth_date DATE,
    nationality VARCHAR(50),
    profile_photo_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    
    INDEX idx_email (email),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 2. AIRLINES TABLE
-- ============================================================================
CREATE TABLE airlines (
    airline_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(3) NOT NULL UNIQUE,
    country VARCHAR(50),
    logo_url VARCHAR(500),
    phone VARCHAR(20),
    email VARCHAR(100),
    website VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_code (code),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 3. AIRPORTS TABLE
-- ============================================================================
CREATE TABLE airports (
    airport_id INT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(3) NOT NULL UNIQUE,
    iata_code VARCHAR(3),
    name VARCHAR(150) NOT NULL,
    city VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL,
    timezone VARCHAR(50),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_code (code),
    INDEX idx_city (city),
    INDEX idx_country (country)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 4. FLIGHTS TABLE (1:M from AIRLINES and AIRPORTS)
-- ============================================================================
CREATE TABLE flights (
    flight_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_id INT NOT NULL,
    flight_number VARCHAR(10) NOT NULL,
    from_airport_id INT NOT NULL,
    to_airport_id INT NOT NULL,
    departure_time DATETIME NOT NULL,
    arrival_time DATETIME NOT NULL,
    base_price DECIMAL(10, 2) NOT NULL,
    discount_percentage DECIMAL(5, 2) DEFAULT 0,
    cabin_class VARCHAR(20),
    total_seats INT NOT NULL DEFAULT 180,
    available_seats INT NOT NULL DEFAULT 180,
    status ENUM('SCHEDULED', 'BOARDING', 'DEPARTED', 'IN_AIR', 'LANDED', 'CANCELLED') DEFAULT 'SCHEDULED',
    is_promo BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (airline_id) REFERENCES airlines(airline_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (from_airport_id) REFERENCES airports(airport_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (to_airport_id) REFERENCES airports(airport_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_airline_id (airline_id),
    INDEX idx_from_airport (from_airport_id),
    INDEX idx_to_airport (to_airport_id),
    INDEX idx_departure_time (departure_time),
    INDEX idx_flight_number (flight_number),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 5. FLIGHT_SEATS TABLE (1:M from FLIGHTS)
-- ============================================================================
CREATE TABLE flight_seats (
    seat_id INT PRIMARY KEY AUTO_INCREMENT,
    flight_id INT NOT NULL,
    seat_number VARCHAR(5) NOT NULL,
    cabin_class VARCHAR(20) NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    price DECIMAL(10, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE KEY unique_flight_seat (flight_id, seat_number),
    
    INDEX idx_flight_id (flight_id),
    INDEX idx_is_available (is_available),
    INDEX idx_cabin_class (cabin_class)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 6. PAYMENT_ACCOUNTS TABLE (1:M from USERS)
-- ============================================================================
CREATE TABLE payment_accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    account_type VARCHAR(50) NOT NULL,
    account_number VARCHAR(100),
    account_holder VARCHAR(100),
    bank_name VARCHAR(100),
    card_brand VARCHAR(50),
    expiry_date VARCHAR(5),
    is_default BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_user_id (user_id),
    INDEX idx_account_type (account_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 7. BOOKINGS TABLE (1:M from USERS and FLIGHTS)
-- ============================================================================
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    flight_id INT NOT NULL,
    booking_reference VARCHAR(20) NOT NULL UNIQUE,
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_price DECIMAL(12, 2) NOT NULL,
    discount_amount DECIMAL(10, 2) DEFAULT 0,
    final_price DECIMAL(12, 2) NOT NULL,
    status ENUM('PENDING', 'CONFIRMED', 'COMPLETED', 'CANCELLED') DEFAULT 'PENDING',
    cabin_class VARCHAR(20),
    number_of_passengers INT NOT NULL DEFAULT 1,
    payment_status ENUM('PENDING', 'PAID', 'FAILED', 'REFUNDED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_user_id (user_id),
    INDEX idx_flight_id (flight_id),
    INDEX idx_booking_reference (booking_reference),
    INDEX idx_booking_date (booking_date),
    INDEX idx_status (status),
    INDEX idx_payment_status (payment_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 8. PASSENGERS TABLE (1:M from BOOKINGS)
-- ============================================================================
CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    id_type VARCHAR(20),
    id_number VARCHAR(50),
    nationality VARCHAR(50),
    birth_date DATE,
    seat_number VARCHAR(5),
    meal_preference VARCHAR(50),
    special_assistance VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_booking_id (booking_id),
    INDEX idx_id_number (id_number),
    INDEX idx_full_name (full_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 9. PAYMENTS TABLE (1:M from BOOKINGS)
-- ============================================================================
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    amount DECIMAL(12, 2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_status ENUM('PENDING', 'PROCESSING', 'SUCCESS', 'FAILED', 'REFUNDED') DEFAULT 'PENDING',
    transaction_id VARCHAR(100),
    transaction_date DATETIME,
    paid_at DATETIME,
    refunded_at DATETIME,
    refund_reason VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_booking_id (booking_id),
    INDEX idx_payment_status (payment_status),
    INDEX idx_transaction_id (transaction_id),
    INDEX idx_paid_at (paid_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 10. NOTIFICATIONS TABLE (1:M from USERS)
-- ============================================================================
CREATE TABLE notifications (
    notification_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    title VARCHAR(100) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50),
    action_url VARCHAR(500),
    is_read BOOLEAN DEFAULT FALSE,
    read_at DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_user_id (user_id),
    INDEX idx_is_read (is_read),
    INDEX idx_created_at (created_at),
    INDEX idx_type (type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 11. PROMOTIONS TABLE
-- ============================================================================
CREATE TABLE promotions (
    promo_id INT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(50) NOT NULL UNIQUE,
    title VARCHAR(100) NOT NULL,
    description TEXT,
    discount_type ENUM('PERCENTAGE', 'FIXED_AMOUNT') NOT NULL,
    discount_value DECIMAL(10, 2) NOT NULL,
    minimum_booking_amount DECIMAL(10, 2),
    maximum_discount DECIMAL(10, 2),
    start_date DATETIME NOT NULL,
    end_date DATETIME NOT NULL,
    max_usage_per_user INT DEFAULT 1,
    total_max_usage INT,
    current_usage INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_code (code),
    INDEX idx_is_active (is_active),
    INDEX idx_start_date (start_date),
    INDEX idx_end_date (end_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 12. SUPPORT_TICKETS TABLE (1:M from USERS)
-- ============================================================================
CREATE TABLE support_tickets (
    ticket_id INT PRIMARY KEY AUTO_INCREMENT,
    ticket_number VARCHAR(20) NOT NULL UNIQUE,
    user_id INT NOT NULL,
    booking_id INT,
    category VARCHAR(50) NOT NULL,
    priority ENUM('LOW', 'NORMAL', 'HIGH', 'URGENT') DEFAULT 'NORMAL',
    subject VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    status ENUM('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED') DEFAULT 'OPEN',
    response TEXT,
    resolved_at DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE SET NULL ON UPDATE CASCADE,
    
    INDEX idx_user_id (user_id),
    INDEX idx_ticket_number (ticket_number),
    INDEX idx_status (status),
    INDEX idx_priority (priority),
    INDEX idx_category (category),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

-- Composite indexes for common queries
ALTER TABLE bookings ADD INDEX idx_user_booking_date (user_id, booking_date);
ALTER TABLE bookings ADD INDEX idx_flight_status (flight_id, status);
ALTER TABLE flights ADD INDEX idx_route_departure (from_airport_id, to_airport_id, departure_time);
ALTER TABLE passengers ADD INDEX idx_booking_name (booking_id, full_name);
ALTER TABLE payments ADD INDEX idx_booking_status (booking_id, payment_status);

-- ============================================================================
-- VIEWS FOR COMMON QUERIES
-- ============================================================================

-- View: Flight details with airport names
CREATE VIEW v_flight_details AS
SELECT 
    f.flight_id,
    f.flight_number,
    a.name AS airline_name,
    ap1.code AS from_airport_code,
    ap1.name AS from_airport_name,
    ap1.city AS from_city,
    ap2.code AS to_airport_code,
    ap2.name AS to_airport_name,
    ap2.city AS to_city,
    f.departure_time,
    f.arrival_time,
    f.base_price,
    f.discount_percentage,
    f.available_seats,
    f.total_seats,
    f.status
FROM flights f
JOIN airlines a ON f.airline_id = a.airline_id
JOIN airports ap1 ON f.from_airport_id = ap1.airport_id
JOIN airports ap2 ON f.to_airport_id = ap2.airport_id;

-- View: Booking details
CREATE VIEW v_booking_details AS
SELECT 
    b.booking_id,
    b.booking_reference,
    u.full_name AS user_name,
    u.email,
    f.flight_number,
    a.name AS airline_name,
    ap1.city AS from_city,
    ap2.city AS to_city,
    f.departure_time,
    b.total_price,
    b.final_price,
    b.status,
    b.payment_status,
    b.number_of_passengers,
    b.booking_date
FROM bookings b
JOIN users u ON b.user_id = u.user_id
JOIN flights f ON b.flight_id = f.flight_id
JOIN airlines a ON f.airline_id = a.airline_id
JOIN airports ap1 ON f.from_airport_id = ap1.airport_id
JOIN airports ap2 ON f.to_airport_id = ap2.airport_id;

-- View: User transaction history
CREATE VIEW v_user_transactions AS
SELECT 
    u.user_id,
    u.email,
    COUNT(b.booking_id) AS total_bookings,
    SUM(b.final_price) AS total_spent,
    MAX(b.booking_date) AS last_booking_date
FROM users u
LEFT JOIN bookings b ON u.user_id = b.user_id
GROUP BY u.user_id, u.email;

-- ============================================================================
-- STORED PROCEDURES
-- ============================================================================

-- Procedure: Get available flights
DELIMITER //
CREATE PROCEDURE sp_get_available_flights(
    IN p_from_airport_id INT,
    IN p_to_airport_id INT,
    IN p_departure_date DATE,
    IN p_cabin_class VARCHAR(20)
)
BEGIN
    SELECT 
        flight_id,
        flight_number,
        airline_id,
        departure_time,
        arrival_time,
        base_price,
        available_seats,
        total_seats
    FROM flights
    WHERE from_airport_id = p_from_airport_id
        AND to_airport_id = p_to_airport_id
        AND DATE(departure_time) = p_departure_date
        AND cabin_class = p_cabin_class
        AND status NOT IN ('CANCELLED', 'DEPARTED')
        AND available_seats > 0
    ORDER BY departure_time ASC;
END //
DELIMITER ;

-- Procedure: Create booking
DELIMITER //
CREATE PROCEDURE sp_create_booking(
    IN p_user_id INT,
    IN p_flight_id INT,
    IN p_total_price DECIMAL(12, 2),
    IN p_cabin_class VARCHAR(20),
    IN p_num_passengers INT,
    OUT p_booking_id INT,
    OUT p_booking_reference VARCHAR(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking creation failed';
    END;
    
    START TRANSACTION;
    
    -- Generate booking reference
    SET p_booking_reference = CONCAT('GO', DATE_FORMAT(NOW(), '%Y%m%d'), LPAD(FLOOR(RAND() * 1000000), 6, '0'));
    
    -- Insert booking
    INSERT INTO bookings (user_id, flight_id, booking_reference, total_price, final_price, cabin_class, number_of_passengers)
    VALUES (p_user_id, p_flight_id, p_booking_reference, p_total_price, p_total_price, p_cabin_class, p_num_passengers);
    
    SET p_booking_id = LAST_INSERT_ID();
    
    -- Update available seats
    UPDATE flights SET available_seats = available_seats - p_num_passengers WHERE flight_id = p_flight_id;
    
    COMMIT;
END //
DELIMITER ;

-- ============================================================================
-- TRIGGERS
-- ============================================================================

-- Trigger: Update flight available seats on booking cancellation
DELIMITER //
CREATE TRIGGER tr_booking_cancel_seats
AFTER UPDATE ON bookings
FOR EACH ROW
BEGIN
    IF NEW.status = 'CANCELLED' AND OLD.status != 'CANCELLED' THEN
        UPDATE flights 
        SET available_seats = available_seats + NEW.number_of_passengers 
        WHERE flight_id = NEW.flight_id;
    END IF;
END //
DELIMITER ;

-- Trigger: Update promo usage count
DELIMITER //
CREATE TRIGGER tr_update_promo_usage
AFTER INSERT ON bookings
FOR EACH ROW
BEGIN
    -- Update promo usage if applicable
    UPDATE promotions 
    SET current_usage = current_usage + 1 
    WHERE promo_id IN (
        SELECT promo_id FROM booking_promos WHERE booking_id = NEW.booking_id
    );
END //
DELIMITER ;

-- ============================================================================
-- DATABASE STATISTICS
-- ============================================================================

-- Total Tables: 12
-- Total 1:M Relationships: 11
-- Total Fields: 95+
-- Indexes: 40+
-- Views: 3
-- Procedures: 2
-- Triggers: 2
-- Normalized: 3NF
-- Charset: UTF8MB4 (supports emoji & international characters)
-- Engine: InnoDB (ACID transactions, foreign keys)

-- ============================================================================
-- END OF SCHEMA
-- ============================================================================

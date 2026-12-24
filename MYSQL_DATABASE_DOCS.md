# 🗄️ Go Flight MySQL Database - Complete Documentation

**Database Name:** `go_flight`  
**Version:** 1.0  
**Created:** December 15, 2025  
**Engine:** InnoDB  
**Charset:** UTF8MB4  

---

## 📋 Table of Contents

1. [Database Overview](#database-overview)
2. [Table Specifications](#table-specifications)
3. [Relationships & Constraints](#relationships--constraints)
4. [Indexes for Performance](#indexes-for-performance)
5. [Views](#views)
6. [Stored Procedures](#stored-procedures)
7. [Triggers](#triggers)
8. [Sample Data](#sample-data)
9. [Query Examples](#query-examples)
10. [Backup & Restore](#backup--restore)

---

## 📊 Database Overview

### 12 Tables

| # | Table | Purpose | Records |
|---|---|---|---|
| 1 | **users** | User profiles & authentication | 100K+ |
| 2 | **airlines** | Airline master data | 50+ |
| 3 | **airports** | Airport master data | 500+ |
| 4 | **flights** | Flight schedules & pricing | 10K+ |
| 5 | **flight_seats** | Seat availability | 1.8M+ |
| 6 | **payment_accounts** | User payment methods | 500K+ |
| 7 | **bookings** | Flight reservations | 1M+ |
| 8 | **passengers** | Booking passengers | 3M+ |
| 9 | **payments** | Payment transactions | 1M+ |
| 10 | **notifications** | User notifications | 5M+ |
| 11 | **promotions** | Discount codes | 1K+ |
| 12 | **support_tickets** | Support inquiries | 100K+ |

### 11 One-to-Many Relationships

```
USERS (1:M)
├─ BOOKINGS
├─ PAYMENT_ACCOUNTS
├─ NOTIFICATIONS
└─ SUPPORT_TICKETS

AIRLINES (1:M)
└─ FLIGHTS

AIRPORTS (1:M)
├─ FLIGHTS (as origin)
└─ FLIGHTS (as destination)

FLIGHTS (1:M)
├─ BOOKINGS
└─ FLIGHT_SEATS

BOOKINGS (1:M)
├─ PASSENGERS
└─ PAYMENTS
```

---

## 🎯 Table Specifications

### 1. USERS
**Purpose:** Store user profiles and authentication data  
**Type:** Core Master Table

```sql
Columns (12):
├─ user_id (PK, AI)
├─ email (UNIQUE)
├─ password (hashed)
├─ full_name
├─ phone
├─ birth_date
├─ nationality
├─ profile_photo_url
├─ created_at
├─ updated_at
├─ is_active
└─ Foreign Keys: 0

Indexes (2):
├─ PRIMARY KEY (user_id)
├─ UNIQUE (email)
├─ INDEX (created_at)
└─ INDEX (email)

Estimated Size: 50-100 MB
Estimated Records: 100,000+
```

---

### 2. AIRLINES
**Purpose:** Store airline information  
**Type:** Reference Table

```sql
Columns (9):
├─ airline_id (PK, AI)
├─ name (UNIQUE)
├─ code (UNIQUE, 3-char IATA)
├─ country
├─ logo_url
├─ phone
├─ email
├─ website
├─ created_at & updated_at

Indexes (3):
├─ PRIMARY KEY (airline_id)
├─ UNIQUE (code)
├─ UNIQUE (name)

Sample Data:
├─ Garuda Indonesia (GA)
├─ Lion Air (JT)
├─ Batik Air (ID)
├─ Singapore Airlines (SQ)
└─ Malaysia Airlines (MH)

Estimated Records: 50-100
```

---

### 3. AIRPORTS
**Purpose:** Store airport information  
**Type:** Reference Table

```sql
Columns (10):
├─ airport_id (PK, AI)
├─ code (UNIQUE, 3-char code)
├─ iata_code
├─ name (full airport name)
├─ city
├─ country
├─ timezone
├─ latitude (geo-location)
├─ longitude (geo-location)
├─ created_at & updated_at

Indexes (4):
├─ PRIMARY KEY (airport_id)
├─ UNIQUE (code)
├─ INDEX (city)
├─ INDEX (country)

Sample Data:
├─ CGK - Jakarta (Soekarno-Hatta)
├─ DPS - Bali (Ngurah Rai)
├─ SUB - Surabaya (Juanda)
├─ MED - Medan (Kuala Namu)
└─ BDJ - Banjarmasin (Syamsudin Noor)

Estimated Records: 500+
```

---

### 4. FLIGHTS
**Purpose:** Store flight schedules and pricing  
**Type:** Transactional Table (1:M from AIRLINES, AIRPORTS)

```sql
Columns (16):
├─ flight_id (PK, AI)
├─ airline_id (FK → airlines)
├─ flight_number (unique identifier)
├─ from_airport_id (FK → airports)
├─ to_airport_id (FK → airports)
├─ departure_time
├─ arrival_time
├─ base_price (in Rupiah)
├─ discount_percentage (0-100)
├─ cabin_class (ECONOMY/PREMIUM/BUSINESS)
├─ total_seats
├─ available_seats
├─ status (SCHEDULED/BOARDING/DEPARTED/IN_AIR/LANDED/CANCELLED)
├─ is_promo (Boolean)
├─ created_at & updated_at

Foreign Keys (3):
├─ airline_id → airlines.airline_id
├─ from_airport_id → airports.airport_id
└─ to_airport_id → airports.airport_id

Indexes (6):
├─ PRIMARY KEY (flight_id)
├─ INDEX (airline_id)
├─ INDEX (from_airport_id)
├─ INDEX (to_airport_id)
├─ INDEX (departure_time)
├─ COMPOSITE (from_airport_id, to_airport_id, departure_time)

Estimated Records: 10,000+
Estimated Size: 500 MB+
```

---

### 5. FLIGHT_SEATS
**Purpose:** Track seat availability per flight  
**Type:** Transactional Table (1:M from FLIGHTS)

```sql
Columns (8):
├─ seat_id (PK, AI)
├─ flight_id (FK → flights)
├─ seat_number (e.g., 1A, 2B, 12C)
├─ cabin_class
├─ is_available (Boolean)
├─ price
├─ created_at & updated_at

Foreign Keys (1):
└─ flight_id → flights.flight_id (CASCADE DELETE)

Unique Constraint:
└─ UNIQUE (flight_id, seat_number)

Indexes (4):
├─ PRIMARY KEY (seat_id)
├─ FOREIGN KEY (flight_id)
├─ INDEX (is_available)
├─ INDEX (cabin_class)

Estimated Records: 1,800,000+ (180 seats × 10,000 flights)
Estimated Size: 200+ MB
```

---

### 6. PAYMENT_ACCOUNTS
**Purpose:** Store user payment methods  
**Type:** Transactional Table (1:M from USERS)

```sql
Columns (11):
├─ account_id (PK, AI)
├─ user_id (FK → users)
├─ account_type (CREDIT_CARD/DEBIT/BANK_TRANSFER/E_WALLET)
├─ account_number
├─ account_holder
├─ bank_name
├─ card_brand (VISA/MASTERCARD/AMEX)
├─ expiry_date
├─ is_default (Boolean)
├─ is_active (Boolean)
├─ created_at & updated_at

Foreign Keys (1):
└─ user_id → users.user_id (CASCADE DELETE)

Indexes (3):
├─ PRIMARY KEY (account_id)
├─ FOREIGN KEY (user_id)
├─ INDEX (account_type)

Estimated Records: 500,000+
Estimated Size: 100 MB+
```

---

### 7. BOOKINGS
**Purpose:** Store flight reservations  
**Type:** Transactional Table (1:M from USERS, FLIGHTS)

```sql
Columns (15):
├─ booking_id (PK, AI)
├─ user_id (FK → users)
├─ flight_id (FK → flights)
├─ booking_reference (UNIQUE, e.g., GO20251215123456)
├─ booking_date
├─ total_price
├─ discount_amount
├─ final_price
├─ status (PENDING/CONFIRMED/COMPLETED/CANCELLED)
├─ cabin_class
├─ number_of_passengers
├─ payment_status (PENDING/PAID/FAILED/REFUNDED)
├─ created_at & updated_at

Foreign Keys (2):
├─ user_id → users.user_id
└─ flight_id → flights.flight_id

Unique Constraint:
└─ UNIQUE (booking_reference)

Indexes (6):
├─ PRIMARY KEY (booking_id)
├─ FOREIGN KEY (user_id)
├─ FOREIGN KEY (flight_id)
├─ INDEX (booking_reference)
├─ COMPOSITE (user_id, booking_date)
└─ COMPOSITE (flight_id, status)

Estimated Records: 1,000,000+
Estimated Size: 1 GB+
```

---

### 8. PASSENGERS
**Purpose:** Store individual passengers in bookings  
**Type:** Transactional Table (1:M from BOOKINGS)

```sql
Columns (10):
├─ passenger_id (PK, AI)
├─ booking_id (FK → bookings)
├─ full_name
├─ id_type (PASSPORT/KTP/DRIVER_LICENSE)
├─ id_number
├─ nationality
├─ birth_date
├─ seat_number
├─ meal_preference
├─ special_assistance
├─ created_at & updated_at

Foreign Keys (1):
└─ booking_id → bookings.booking_id (CASCADE DELETE)

Indexes (4):
├─ PRIMARY KEY (passenger_id)
├─ FOREIGN KEY (booking_id)
├─ INDEX (id_number)
├─ INDEX (full_name)

Estimated Records: 3,000,000+ (avg 3 passengers per booking)
Estimated Size: 500 MB+
```

---

### 9. PAYMENTS
**Purpose:** Store payment transaction records  
**Type:** Transactional Table (1:M from BOOKINGS)

```sql
Columns (13):
├─ payment_id (PK, AI)
├─ booking_id (FK → bookings)
├─ amount
├─ payment_method (CREDIT_CARD/BANK_TRANSFER/E_WALLET)
├─ payment_status (PENDING/PROCESSING/SUCCESS/FAILED/REFUNDED)
├─ transaction_id (gateway transaction ID)
├─ transaction_date
├─ paid_at
├─ refunded_at
├─ refund_reason
├─ created_at & updated_at

Foreign Keys (1):
└─ booking_id → bookings.booking_id

Indexes (5):
├─ PRIMARY KEY (payment_id)
├─ FOREIGN KEY (booking_id)
├─ INDEX (payment_status)
├─ INDEX (transaction_id)
├─ INDEX (paid_at)

Estimated Records: 1,000,000+
Estimated Size: 300 MB+
```

---

### 10. NOTIFICATIONS
**Purpose:** Store user notifications  
**Type:** Transactional Table (1:M from USERS)

```sql
Columns (8):
├─ notification_id (PK, AI)
├─ user_id (FK → users)
├─ title
├─ message
├─ type (BOOKING/PAYMENT/PROMO/REMINDER/SYSTEM)
├─ action_url
├─ is_read (Boolean)
├─ read_at
├─ created_at

Foreign Keys (1):
└─ user_id → users.user_id (CASCADE DELETE)

Indexes (5):
├─ PRIMARY KEY (notification_id)
├─ FOREIGN KEY (user_id)
├─ INDEX (is_read)
├─ INDEX (created_at)
├─ INDEX (type)

Estimated Records: 5,000,000+
Estimated Size: 1 GB+
```

---

### 11. PROMOTIONS
**Purpose:** Store discount codes and promotions  
**Type:** Master Table

```sql
Columns (13):
├─ promo_id (PK, AI)
├─ code (UNIQUE, e.g., FLIGHT40)
├─ title
├─ description
├─ discount_type (PERCENTAGE/FIXED_AMOUNT)
├─ discount_value
├─ minimum_booking_amount
├─ maximum_discount
├─ start_date
├─ end_date
├─ max_usage_per_user
├─ total_max_usage
├─ current_usage
├─ is_active (Boolean)
├─ created_at & updated_at

Unique Constraint:
└─ UNIQUE (code)

Indexes (4):
├─ PRIMARY KEY (promo_id)
├─ UNIQUE (code)
├─ INDEX (is_active)
├─ INDEX (start_date, end_date)

Sample Promos:
├─ FLIGHT40: 40% discount
├─ NEWUSER: 25% for new users
├─ WEEKEND: 15% weekend discount
└─ WEEKEND: Early bird (35% discount)

Estimated Records: 1,000+
```

---

### 12. SUPPORT_TICKETS
**Purpose:** Store customer support inquiries  
**Type:** Transactional Table (1:M from USERS)

```sql
Columns (14):
├─ ticket_id (PK, AI)
├─ ticket_number (UNIQUE, e.g., TKT-20251215-001)
├─ user_id (FK → users)
├─ booking_id (FK → bookings, nullable)
├─ category (FLIGHT/BOOKING/PAYMENT/REFUND/ACCOUNT/TECHNICAL/OTHER)
├─ priority (LOW/NORMAL/HIGH/URGENT)
├─ subject
├─ message
├─ status (OPEN/IN_PROGRESS/RESOLVED/CLOSED)
├─ response
├─ resolved_at
├─ created_at & updated_at

Foreign Keys (2):
├─ user_id → users.user_id
└─ booking_id → bookings.booking_id (SET NULL on delete)

Unique Constraint:
└─ UNIQUE (ticket_number)

Indexes (6):
├─ PRIMARY KEY (ticket_id)
├─ FOREIGN KEY (user_id)
├─ INDEX (ticket_number)
├─ INDEX (status)
├─ INDEX (priority)
├─ INDEX (created_at)

Estimated Records: 100,000+
Estimated Size: 50 MB+
```

---

## 🔗 Relationships & Constraints

### Foreign Key Constraints

| Parent | Child | Type | Action |
|---|---|---|---|
| users | bookings | 1:M | RESTRICT (can't delete user with bookings) |
| users | payment_accounts | 1:M | CASCADE (delete accounts with user) |
| users | notifications | 1:M | CASCADE |
| users | support_tickets | 1:M | RESTRICT |
| airlines | flights | 1:M | RESTRICT |
| airports | flights (from) | 1:M | RESTRICT |
| airports | flights (to) | 1:M | RESTRICT |
| flights | bookings | 1:M | RESTRICT |
| flights | flight_seats | 1:M | CASCADE |
| bookings | passengers | 1:M | CASCADE |
| bookings | payments | 1:M | RESTRICT |
| bookings | support_tickets | 1:M | SET NULL |

---

## 📈 Indexes for Performance

### Primary Keys (12)
- One per table for unique identification

### Unique Keys (6)
- users.email
- airlines.code, airlines.name
- airports.code
- bookings.booking_reference
- promotions.code
- support_tickets.ticket_number

### Composite Indexes (3)
- bookings(user_id, booking_date) - find user's recent bookings
- bookings(flight_id, status) - find bookings by flight & status
- flights(from_airport_id, to_airport_id, departure_time) - search flights by route

### Foreign Key Indexes (12)
- Automatically created for all foreign keys

### Search Indexes (15+)
- flights.departure_time, flight_number, status
- airports.city, country
- support_tickets.status, priority, category
- payments.payment_status, transaction_id
- notifications.is_read, type
- passengers.id_number, full_name

---

## 🔍 Views

### 1. v_flight_details
Shows flight information with airline and airport details

```sql
SELECT flight details with:
- Flight number & airline name
- Origin & destination airports (codes, names, cities)
- Departure & arrival times
- Pricing and seat availability
- Flight status
```

### 2. v_booking_details
Shows complete booking information

```sql
SELECT booking information with:
- User details (name, email)
- Flight details (airline, route, time)
- Pricing (total, final, discount)
- Booking & payment status
- Passenger count
```

### 3. v_user_transactions
Shows user spending & booking history

```sql
SELECT user analytics with:
- Total bookings count
- Total amount spent
- Last booking date
- User email & ID
```

---

## ⚙️ Stored Procedures

### 1. sp_get_available_flights
**Purpose:** Search available flights by route and date

```sql
CALL sp_get_available_flights(
    @from_airport_id := 1,    -- CGK
    @to_airport_id := 2,      -- DPS
    @departure_date := '2025-12-25',
    @cabin_class := 'ECONOMY'
);

Returns:
- flight_id, flight_number
- departure_time, arrival_time
- base_price
- available_seats, total_seats
```

### 2. sp_create_booking
**Purpose:** Create new booking with transaction safety

```sql
CALL sp_create_booking(
    @user_id := 1,
    @flight_id := 100,
    @total_price := 1500000,
    @cabin_class := 'ECONOMY',
    @num_passengers := 2,
    @booking_id := NULL,           -- OUT parameter
    @booking_reference := NULL     -- OUT parameter
);

Returns:
- booking_id (newly created)
- booking_reference (e.g., GO20251215123456)
```

---

## 🔔 Triggers

### 1. tr_booking_cancel_seats
**Triggered on:** UPDATE bookings  
**Purpose:** Return seats to availability when booking cancelled

```sql
When booking.status changes to 'CANCELLED':
- flights.available_seats += booking.number_of_passengers
- Automatic seat restoration
```

### 2. tr_update_promo_usage
**Triggered on:** INSERT bookings  
**Purpose:** Track promotion code usage

```sql
When new booking created:
- promotions.current_usage += 1
- Check if promo reached max usage
- Disable promo if max reached
```

---

## 📊 Sample Data

### Airlines
```sql
INSERT INTO airlines VALUES
(1, 'Garuda Indonesia', 'GA', 'Indonesia', 'logo.png', ...),
(2, 'Lion Air', 'JT', 'Indonesia', 'logo.png', ...),
(3, 'Batik Air', 'ID', 'Indonesia', 'logo.png', ...),
(4, 'Singapore Airlines', 'SQ', 'Singapore', 'logo.png', ...);
```

### Airports
```sql
INSERT INTO airports VALUES
(1, 'CGK', 'CGK', 'Soekarno-Hatta', 'Jakarta', 'Indonesia', 'Asia/Jakarta', ...),
(2, 'DPS', 'DPS', 'Ngurah Rai', 'Bali', 'Indonesia', 'Asia/Jakarta', ...),
(3, 'SUB', 'SUB', 'Juanda', 'Surabaya', 'Indonesia', 'Asia/Jakarta', ...);
```

### Sample Flight
```sql
INSERT INTO flights VALUES
(1, 1, 'GA123', 1, 2, '2025-12-25 08:00:00', '2025-12-25 11:00:00', 1500000, 10, 'ECONOMY', 180, 150, 'SCHEDULED', FALSE, NOW(), NOW());
```

---

## 🔎 Query Examples

### 1. Search Flights
```sql
SELECT * FROM v_flight_details
WHERE from_airport_id = 1 
  AND to_airport_id = 2
  AND DATE(departure_time) = '2025-12-25'
  AND available_seats > 0
ORDER BY departure_time;
```

### 2. Get User Bookings
```sql
SELECT * FROM v_booking_details
WHERE user_id = 1
ORDER BY booking_date DESC;
```

### 3. Find Pending Payments
```sql
SELECT p.*, b.booking_reference
FROM payments p
JOIN bookings b ON p.booking_id = b.booking_id
WHERE p.payment_status = 'PENDING'
  AND p.created_at < DATE_SUB(NOW(), INTERVAL 24 HOUR);
```

### 4. Get User Spending
```sql
SELECT * FROM v_user_transactions
WHERE user_id = 1;
```

### 5. Active Promotions
```sql
SELECT * FROM promotions
WHERE is_active = TRUE
  AND NOW() BETWEEN start_date AND end_date
  AND (total_max_usage IS NULL OR current_usage < total_max_usage);
```

### 6. Support Tickets by Priority
```sql
SELECT * FROM support_tickets
WHERE status IN ('OPEN', 'IN_PROGRESS')
ORDER BY 
  CASE WHEN priority = 'URGENT' THEN 1
       WHEN priority = 'HIGH' THEN 2
       WHEN priority = 'NORMAL' THEN 3
       ELSE 4 END,
  created_at ASC;
```

---

## 💾 Backup & Restore

### Backup Database
```bash
mysqldump -u root -p go_flight > go_flight_backup_$(date +%Y%m%d).sql
```

### Restore Database
```bash
mysql -u root -p go_flight < go_flight_backup_20251215.sql
```

### Backup Specific Table
```bash
mysqldump -u root -p go_flight bookings > bookings_backup.sql
```

---

## 🔐 Security Considerations

1. **Passwords:** Store hashed (use bcrypt/argon2), never plain text
2. **Payment Data:** PCI-DSS compliant, encrypt sensitive fields
3. **Access Control:** Implement role-based access (admin, user, support)
4. **Audit Trail:** Log all sensitive operations
5. **Backups:** Regular automated backups (daily)
6. **Encryption:** Use SSL/TLS for all connections

---

## 📈 Performance Optimization

1. **Connection Pooling:** Use database connection pool
2. **Query Caching:** Cache frequent queries
3. **Archival:** Archive old notifications and tickets
4. **Partitioning:** Partition large tables by date
5. **Replication:** Master-slave setup for high availability

---

## 📊 Database Statistics

| Metric | Value |
|---|---|
| Tables | 12 |
| 1:M Relationships | 11 |
| Indexes | 40+ |
| Views | 3 |
| Procedures | 2 |
| Triggers | 2 |
| Estimated Total Size | 5 GB+ |
| Estimated Records | 10M+ |
| Normalization | 3NF |
| Engine | InnoDB |
| Charset | UTF8MB4 |
| Timezone | UTC |

---

**Created:** December 15, 2025  
**Version:** 1.0  
**Status:** Production Ready

-- =========================================================
-- HOTEL MANAGEMENT SYSTEM
-- =========================================================

DROP DATABASE IF EXISTS hotel_management;
CREATE DATABASE hotel_management;
USE hotel_management;

-- Users
CREATE TABLE users (
    user_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    phone_number VARCHAR(20),
    mail_id VARCHAR(100),
    billing_address VARCHAR(255)
);

-- Items
CREATE TABLE items (
    item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10,2)
);

-- Bookings
CREATE TABLE bookings (
    booking_id VARCHAR(50) PRIMARY KEY,
    booking_date DATETIME,
    room_no VARCHAR(50),
    user_id VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- Booking Commercials
CREATE TABLE booking_commercials (
    id VARCHAR(50) PRIMARY KEY,
    booking_id VARCHAR(50),
    bill_id VARCHAR(50),
    bill_date DATETIME,
    item_id VARCHAR(50),
    item_quantity DECIMAL(10,2),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

-- Dummy Data
INSERT INTO users VALUES
('21wrcxuy-67erfn','John Doe','9700000001','john.doe@example.com','12 Street A, ABC City'),
('98abc123-xy789','Jane Smith','9700000002','jane.smith@example.com','45 Street B, XYZ City');

INSERT INTO items VALUES
('itm-a9e8-q8fu','Tawa Paratha',18),
('itm-a07vh-aer8','Mix Veg',89),
('itm-w978-23u4','Paneer Butter Masala',150);

INSERT INTO bookings VALUES
('bk-09f3e-95hj','2021-09-23 07:36:48','rm-bhf9-aerjn','21wrcxuy-67erfn'),
('bk-q034-q4o','2021-11-15 10:20:00','rm-xy12-abcd','98abc123-xy789');

INSERT INTO booking_commercials VALUES
('q34r-3q4o8-q34u','bk-09f3e-95hj','bl-0a87y-q340','2021-09-23 12:03:22','itm-a9e8-q8fu',3),
('q3o4-ahf32-o2u4','bk-09f3e-95hj','bl-0a87y-q340','2021-09-23 12:03:22','itm-a07vh-aer8',1),
('134lr-oyfo8-3qk4','bk-q034-q4o','bl-34qhd-r7h8','2021-11-15 12:05:37','itm-w978-23u4',2);

-- =========================================================
-- CLINIC MANAGEMENT SYSTEM
-- =========================================================

DROP DATABASE IF EXISTS clinic_management;
CREATE DATABASE clinic_management;
USE clinic_management;

-- Clinics
CREATE TABLE clinics (
    cid VARCHAR(50) PRIMARY KEY,
    clinic_name VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100)
);

-- Customer
CREATE TABLE customer (
    uid VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    mobile VARCHAR(20)
);

-- Clinic Sales
CREATE TABLE clinic_sales (
    oid VARCHAR(50) PRIMARY KEY,
    uid VARCHAR(50),
    cid VARCHAR(50),
    amount DECIMAL(10,2),
    datetime DATETIME,
    sales_channel VARCHAR(50),
    FOREIGN KEY (uid) REFERENCES customer(uid),
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

-- Expenses
CREATE TABLE expenses (
    eid VARCHAR(50) PRIMARY KEY,
    cid VARCHAR(50),
    description VARCHAR(255),
    amount DECIMAL(10,2),
    datetime DATETIME,
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

-- Dummy Data
INSERT INTO clinics VALUES
('cnc-0100001','XYZ Clinic','Hyderabad','Telangana','India'),
('cnc-0100002','ABC Clinic','Mumbai','Maharashtra','India');

INSERT INTO customer VALUES
('bk-09f3e-95hj','Jon Doe','9700000003'),
('uid-12345','Alice Brown','9700000004');

INSERT INTO clinic_sales VALUES
('ord-00100-00100','bk-09f3e-95hj','cnc-0100001',24999,'2021-09-23 12:03:22','sodat'),
('ord-00100-00101','uid-12345','cnc-0100002',15000,'2021-11-10 15:45:00','online');

INSERT INTO expenses VALUES
('exp-0100-00100','cnc-0100001','First-aid supplies',557,'2021-09-23 07:36:48'),
('exp-0100-00101','cnc-0100002','Equipment maintenance',2000,'2021-11-10 09:00:00');

-- =========================================================
-- QUESTIONS
-- =========================================================

-- 1. Last booked room per user
SELECT u.user_id, b.room_no
FROM users u
JOIN bookings b ON u.user_id = b.user_id
WHERE b.booking_date = (
    SELECT MAX(b2.booking_date)
    FROM bookings b2
    WHERE b2.user_id = u.user_id
);

-- 2. Bookings in November 2021 with total billing
SELECT b.booking_id, SUM(i.item_rate * bc.item_quantity) AS total_amount
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
WHERE b.booking_date BETWEEN '2021-11-01' AND '2021-11-30'
GROUP BY b.booking_id;

-- 3. Bills in October 2021 > 1000
SELECT bc.bill_id, SUM(i.item_rate * bc.item_quantity) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date BETWEEN '2021-10-01' AND '2021-10-31'
GROUP BY bc.bill_id
HAVING SUM(i.item_rate * bc.item_quantity) > 1000;

-- 4. Most and least ordered item per month (2021)
WITH monthly_orders AS (
    SELECT MONTH(bc.bill_date) AS month, bc.item_id, SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY MONTH(bc.bill_date), bc.item_id
)
SELECT m.month, i.item_name,
       CASE WHEN m.total_qty = (
            SELECT MAX(total_qty) FROM monthly_orders mo WHERE mo.month = m.month
       ) THEN 'Most Ordered'
            WHEN m.total_qty = (
            SELECT MIN(total_qty) FROM monthly_orders mo WHERE mo.month = m.month
       ) THEN 'Least Ordered'
       END AS order_status
FROM monthly_orders m
JOIN items i ON m.item_id = i.item_id;

-- 5. Customers with second highest bill per month (2021)
WITH monthly_bills AS (
    SELECT MONTH(bc.bill_date) AS month, bc.bill_id, b.user_id,
           SUM(i.item_rate * bc.item_quantity) AS bill_amount
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    JOIN bookings b ON bc.booking_id = b.booking_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY MONTH(bc.bill_date), bc.bill_id, b.user_id
),
ranked AS (
    SELECT month, user_id, bill_amount,
           DENSE_RANK() OVER (PARTITION BY month ORDER BY bill_amount DESC) AS rnk
    FROM monthly_bills
)
SELECT month, user_id, bill_amount
FROM ranked
WHERE rnk = 2;

-- ============================================================
-- FLIGHT RESERVATION SYSTEM
-- MySQL 8.x - Complete Database Design and Practical Queries
-- Source: User-provided "sql project word codegnan.docx"
-- ============================================================

-- 1. DATABASE CREATION
CREATE DATABASE IF NOT EXISTS FlightBooking;
USE FlightBooking;

-- 2. TABLE CREATION
-- Create parent tables before child tables.

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    registered_date DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Airport (
    airport_id INT PRIMARY KEY AUTO_INCREMENT,
    airport_code CHAR(3) NOT NULL UNIQUE,
    airport_name VARCHAR(120) NOT NULL,
    city VARCHAR(60) NOT NULL,
    state VARCHAR(60) NOT NULL
);

CREATE TABLE Airline (
    airline_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_name VARCHAR(100) NOT NULL,
    airline_code VARCHAR(5) NOT NULL UNIQUE
);

CREATE TABLE Flight (
    flight_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_id INT NOT NULL,
    flight_number VARCHAR(15) NOT NULL,
    source_airport_id INT NOT NULL,
    destination_airport_id INT NOT NULL,
    CONSTRAINT fk_flight_airline
        FOREIGN KEY (airline_id) REFERENCES Airline(airline_id),
    CONSTRAINT fk_flight_source
        FOREIGN KEY (source_airport_id) REFERENCES Airport(airport_id),
    CONSTRAINT fk_flight_destination
        FOREIGN KEY (destination_airport_id) REFERENCES Airport(airport_id),
    CONSTRAINT uq_airline_flight UNIQUE (airline_id, flight_number),
    CONSTRAINT chk_different_airports
        CHECK (source_airport_id <> destination_airport_id)
);

CREATE TABLE Flight_Schedule (
    schedule_id INT PRIMARY KEY AUTO_INCREMENT,
    flight_id INT NOT NULL,
    departure_date DATE NOT NULL,
    departure_time TIME NOT NULL,
    arrival_time TIME NOT NULL,
    base_fare DECIMAL(10,2) NOT NULL,
    schedule_status VARCHAR(20) NOT NULL DEFAULT 'SCHEDULED',
    FOREIGN KEY (flight_id) REFERENCES Flight(flight_id),
    CHECK (base_fare > 0),
    CHECK (schedule_status IN ('SCHEDULED','DELAYED','CANCELLED','COMPLETED'))
);

CREATE TABLE Seat (
    seat_id INT PRIMARY KEY AUTO_INCREMENT,
    schedule_id INT NOT NULL,
    seat_number VARCHAR(6) NOT NULL,
    seat_type VARCHAR(20) NOT NULL DEFAULT 'STANDARD',
    seat_status VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',
    FOREIGN KEY (schedule_id) REFERENCES Flight_Schedule(schedule_id),
    UNIQUE (schedule_id, seat_number),
    CHECK (seat_status IN ('AVAILABLE','BOOKED','BLOCKED'))
);

CREATE TABLE Booking (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    schedule_id INT NOT NULL,
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    booking_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (schedule_id) REFERENCES Flight_Schedule(schedule_id),
    CHECK (total_amount >= 0),
    CHECK (booking_status IN ('PENDING','CONFIRMED','CANCELLED','COMPLETED'))
);

CREATE TABLE Passenger (
    passenger_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL UNIQUE,
    passenger_name VARCHAR(100) NOT NULL,
    age TINYINT UNSIGNED NOT NULL,
    gender VARCHAR(15),
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id)
);

CREATE TABLE Booking_Seat (
    booking_seat_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL UNIQUE,
    seat_id INT NOT NULL,
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id),
    FOREIGN KEY (seat_id) REFERENCES Seat(seat_id)
);

CREATE TABLE Payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL UNIQUE,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(25),
    payment_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    payment_date DATETIME,
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id),
    CHECK (amount >= 0),
    CHECK (payment_status IN ('PENDING','PAID','FAILED','REFUNDED')),
    CHECK (payment_method IS NULL OR payment_method IN ('UPI','CARD','NET_BANKING'))
);

CREATE TABLE Cancellation (
    cancellation_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL UNIQUE,
    cancellation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reason VARCHAR(255),
    refund_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    refund_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id),
    CHECK (refund_amount >= 0),
    CHECK (refund_status IN ('PENDING','PROCESSED','REJECTED','NOT_APPLICABLE'))
);

-- 3. SELECT DATABASE AND CHECK TABLES
USE FlightBooking;
SELECT DATABASE();
SHOW TABLES;

-- 4. INSERT SAMPLE DATA
-- Sample records are fictional and intended for practice.

-- A. Airport
INSERT INTO Airport (airport_code, airport_name, city, state) VALUES
('HYD', 'Rajiv Gandhi International Airport', 'Hyderabad', 'Telangana'),
('BLR', 'Kempegowda International Airport', 'Bengaluru', 'Karnataka'),
('MAA', 'Chennai International Airport', 'Chennai', 'Tamil Nadu'),
('DEL', 'Indira Gandhi International Airport', 'Delhi', 'Delhi'),
('BOM', 'Chhatrapati Shivaji Maharaj International Airport', 'Mumbai', 'Maharashtra');

-- B. Airline
INSERT INTO Airline (airline_name, airline_code) VALUES
('IndiGo', '6E'),
('Air India', 'AI'),
('Akasa Air', 'QP');

-- C. Customer
INSERT INTO Customer
(customer_name, email, phone, password_hash, registered_date) VALUES
('Rahul Sharma', 'rahul@example.com', '9000000001', 'demo_hash_rahul', '2026-01-10'),
('Priya Reddy', 'priya@example.com', '9000000002', 'demo_hash_priya', '2026-02-15'),
('Arjun Kumar', 'arjun@example.com', '9000000003', 'demo_hash_arjun', '2026-03-20');

-- D. Flight
INSERT INTO Flight
(airline_id, flight_number, source_airport_id, destination_airport_id)
VALUES
(1, '6E-501', 1, 2),
(2, 'AI-540', 2, 3),
(3, 'QP-130', 4, 5),
(1, '6E-220', 3, 1);

-- E. Flight Schedule
INSERT INTO Flight_Schedule
(flight_id, departure_date, departure_time, arrival_time, base_fare, schedule_status)
VALUES
(1, '2027-01-15', '08:00:00', '09:15:00', 4500.00, 'SCHEDULED'),
(2, '2027-01-16', '10:30:00', '11:45:00', 5200.00, 'SCHEDULED'),
(3, '2027-01-17', '14:00:00', '16:10:00', 6100.00, 'SCHEDULED'),
(4, '2027-01-18', '18:00:00', '19:20:00', 4300.00, 'SCHEDULED');

-- F. Seat
INSERT INTO Seat (schedule_id, seat_number, seat_type, seat_status) VALUES
(1, '1A', 'WINDOW', 'AVAILABLE'),
(1, '1B', 'STANDARD', 'AVAILABLE'),
(1, '2A', 'WINDOW', 'AVAILABLE'),
(1, '2B', 'STANDARD', 'AVAILABLE'),
(1, '3A', 'WINDOW', 'AVAILABLE'),
(2, '1A', 'WINDOW', 'AVAILABLE'),
(2, '1B', 'STANDARD', 'AVAILABLE'),
(2, '2A', 'WINDOW', 'AVAILABLE'),
(2, '2B', 'STANDARD', 'AVAILABLE'),
(2, '3A', 'WINDOW', 'AVAILABLE'),
(3, '1A', 'WINDOW', 'AVAILABLE'),
(3, '1B', 'STANDARD', 'AVAILABLE'),
(3, '2A', 'WINDOW', 'AVAILABLE'),
(3, '2B', 'STANDARD', 'AVAILABLE'),
(3, '3A', 'WINDOW', 'AVAILABLE'),
(4, '1A', 'WINDOW', 'AVAILABLE'),
(4, '1B', 'STANDARD', 'AVAILABLE'),
(4, '2A', 'WINDOW', 'AVAILABLE'),
(4, '2B', 'STANDARD', 'AVAILABLE'),
(4, '3A', 'WINDOW', 'AVAILABLE');

-- G. Booking
INSERT INTO Booking
(customer_id, schedule_id, total_amount, booking_status)
VALUES
(1, 1, 4500.00, 'CONFIRMED'),
(2, 2, 5200.00, 'CONFIRMED'),
(3, 3, 6100.00, 'PENDING');

-- H. Passenger
INSERT INTO Passenger (booking_id, passenger_name, age, gender) VALUES
(1, 'Rahul Sharma', 25, 'Male'),
(2, 'Priya Reddy', 23, 'Female'),
(3, 'Arjun Kumar', 28, 'Male');

-- I. Booking Seat
INSERT INTO Booking_Seat (booking_id, seat_id) VALUES
(1, 1),
(2, 6),
(3, 11);

-- J. Payment
INSERT INTO Payment
(booking_id, amount, payment_method, payment_status, payment_date)
VALUES
(1, 4500.00, 'UPI', 'PAID', CURRENT_TIMESTAMP),
(2, 5200.00, 'CARD', 'PAID', CURRENT_TIMESTAMP),
(3, 6100.00, 'NET_BANKING', 'PENDING', NULL);

-- K. Cancellation
-- Demonstration record; booking/payment statuses are not automatically
-- synchronized by this insert in the original project instructions.
INSERT INTO Cancellation
(booking_id, reason, refund_amount, refund_status)
VALUES
(2, 'Customer requested cancellation', 5200.00, 'PENDING');

-- 5. VERIFY INSERTED RECORDS
SELECT * FROM Customer;
SELECT * FROM Airport;
SELECT * FROM Airline;
SELECT * FROM Flight;
SELECT * FROM Flight_Schedule;
SELECT * FROM Seat;
SELECT * FROM Booking;
SELECT * FROM Passenger;
SELECT * FROM Booking_Seat;
SELECT * FROM Payment;
SELECT * FROM Cancellation;

-- 6. BASIC DATA OPERATIONS

-- A. WHERE
-- Find flights departing from Hyderabad (airport_id 1 in sample data).
SELECT * FROM Flight
WHERE source_airport_id = 1;

-- B. ORDER BY
-- Show schedules from lowest fare to highest fare.
SELECT * FROM Flight_Schedule
ORDER BY base_fare ASC;

-- C. LIMIT
-- Display the first two customers.
SELECT * FROM Customer
ORDER BY customer_id
LIMIT 2;

-- D. UPDATE
-- Change a customer's phone number.
UPDATE Customer
SET phone = '9000000011'
WHERE customer_id = 1;

-- Change a schedule's fare.
UPDATE Flight_Schedule
SET base_fare = 4700.00
WHERE schedule_id = 1;

-- E. DELETE
-- Delete a cancellation record using its primary key.
-- Check the row with SELECT before running this statement.
-- DELETE FROM Cancellation WHERE cancellation_id = 1;

-- F. TRUNCATE, DROP TABLE AND DROP DATABASE
-- These are destructive examples; keep commented unless intentional.
-- TRUNCATE TABLE table_name;
-- DROP TABLE table_name;
-- DROP DATABASE FlightBooking;

-- 7. JOIN QUERIES

-- A. INNER JOIN: booking, customer and passenger
SELECT b.booking_id, c.customer_name, p.passenger_name,
       b.booking_status, b.total_amount
FROM Booking b
INNER JOIN Customer c ON b.customer_id = c.customer_id
INNER JOIN Passenger p ON b.booking_id = p.booking_id;

-- B. Flight route and schedule details
SELECT f.flight_number, al.airline_name,
       src.city AS source_city, dest.city AS destination_city,
       fs.departure_date, fs.departure_time, fs.base_fare
FROM Flight f
INNER JOIN Airline al ON f.airline_id = al.airline_id
INNER JOIN Airport src ON f.source_airport_id = src.airport_id
INNER JOIN Airport dest ON f.destination_airport_id = dest.airport_id
INNER JOIN Flight_Schedule fs ON f.flight_id = fs.flight_id;

-- C. LEFT JOIN: customers with or without bookings
SELECT c.customer_id, c.customer_name, b.booking_id
FROM Customer c
LEFT JOIN Booking b ON c.customer_id = b.customer_id;

-- D. RIGHT JOIN: all schedules and matching flights
SELECT fs.schedule_id, fs.departure_date, f.flight_number
FROM Flight f
RIGHT JOIN Flight_Schedule fs ON f.flight_id = fs.flight_id;

-- E. CROSS JOIN: combinations of airlines and airports
SELECT al.airline_name, ap.city
FROM Airline al
CROSS JOIN Airport ap;

-- F. SELF JOIN: customers registered on the same date
SELECT c1.customer_name AS customer_one,
       c2.customer_name AS customer_two,
       c1.registered_date
FROM Customer c1
JOIN Customer c2
  ON c1.registered_date = c2.registered_date
 AND c1.customer_id < c2.customer_id;

-- 8. AGGREGATE FUNCTIONS AND GROUP BY

-- Count bookings for each customer.
SELECT c.customer_name, COUNT(b.booking_id) AS total_bookings
FROM Customer c
LEFT JOIN Booking b ON c.customer_id = b.customer_id
GROUP BY c.customer_id, c.customer_name;

-- Total paid amount for each payment method.
SELECT payment_method, SUM(amount) AS total_paid
FROM Payment
WHERE payment_status = 'PAID'
GROUP BY payment_method;

-- Customers who have made more than one booking.
SELECT customer_id, COUNT(*) AS booking_count
FROM Booking
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Average and highest schedule fare.
SELECT AVG(base_fare) AS average_fare,
       MAX(base_fare) AS highest_fare
FROM Flight_Schedule;

-- 9. TRIGGERS
-- Create triggers after loading the sample data, as advised in the document.

-- A. Validate seat availability and matching schedule before assigning.
DELIMITER //

CREATE TRIGGER trg_before_booking_seat_insert
BEFORE INSERT ON Booking_Seat
FOR EACH ROW
BEGIN
    DECLARE v_booking_schedule INT;
    DECLARE v_seat_schedule INT;
    DECLARE v_seat_status VARCHAR(20);

    SELECT schedule_id INTO v_booking_schedule
    FROM Booking
    WHERE booking_id = NEW.booking_id;

    SELECT schedule_id, seat_status
    INTO v_seat_schedule, v_seat_status
    FROM Seat
    WHERE seat_id = NEW.seat_id;

    IF v_booking_schedule <> v_seat_schedule THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Seat does not belong to the booking schedule';
    END IF;

    IF v_seat_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Selected seat is not available';
    END IF;
END//

DELIMITER ;

-- B. Mark a seat as booked after assigning it.
DELIMITER //

CREATE TRIGGER trg_after_booking_seat_insert
AFTER INSERT ON Booking_Seat
FOR EACH ROW
BEGIN
    UPDATE Seat
    SET seat_status = 'BOOKED'
    WHERE seat_id = NEW.seat_id;
END//

DELIMITER ;

-- C. Release the seat when a booking is cancelled.
DELIMITER //

CREATE TRIGGER trg_after_booking_cancel
AFTER UPDATE ON Booking
FOR EACH ROW
BEGIN
    IF NEW.booking_status = 'CANCELLED'
       AND OLD.booking_status <> 'CANCELLED' THEN
        UPDATE Seat s
        INNER JOIN Booking_Seat bs ON s.seat_id = bs.seat_id
        SET s.seat_status = 'AVAILABLE'
        WHERE bs.booking_id = NEW.booking_id;
    END IF;
END//

DELIMITER ;

-- 10. VIEW
CREATE VIEW BookingDetails AS
SELECT b.booking_id, c.customer_name, p.passenger_name,
       f.flight_number, src.city AS source_city,
       dest.city AS destination_city, fs.departure_date,
       b.total_amount, b.booking_status
FROM Booking b
JOIN Customer c ON b.customer_id = c.customer_id
JOIN Passenger p ON b.booking_id = p.booking_id
JOIN Flight_Schedule fs ON b.schedule_id = fs.schedule_id
JOIN Flight f ON fs.flight_id = f.flight_id
JOIN Airport src ON f.source_airport_id = src.airport_id
JOIN Airport dest ON f.destination_airport_id = dest.airport_id;

SELECT * FROM BookingDetails;

-- 11. STORED PROCEDURE
DELIMITER //

CREATE PROCEDURE GetCustomerBookings(IN p_customer_id INT)
BEGIN
    SELECT b.booking_id, b.booking_date, b.total_amount,
           b.booking_status, fs.departure_date,
           f.flight_number
    FROM Booking b
    JOIN Flight_Schedule fs ON b.schedule_id = fs.schedule_id
    JOIN Flight f ON fs.flight_id = f.flight_id
    WHERE b.customer_id = p_customer_id;
END//

DELIMITER ;

CALL GetCustomerBookings(1);

-- 12. SUBQUERIES

-- Schedules whose fare is above the average fare.
SELECT schedule_id, flight_id, base_fare
FROM Flight_Schedule
WHERE base_fare > (
    SELECT AVG(base_fare)
    FROM Flight_Schedule
);

-- Customers who have at least one booking.
SELECT customer_id, customer_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Booking
);

-- 13. TRANSACTIONS
-- Run either COMMIT or ROLLBACK for a transaction, not both.
START TRANSACTION;

UPDATE Booking
SET booking_status = 'CANCELLED'
WHERE booking_id = 3;

-- Check the result before deciding.
SELECT * FROM Booking WHERE booking_id = 3;

-- Keep the change:
-- COMMIT;

-- Or undo the transaction instead:
-- ROLLBACK;

-- Example SAVEPOINT practice:
-- SAVEPOINT before_another_change;
-- ROLLBACK TO SAVEPOINT before_another_change;
-- COMMIT;

-- 14. USEFUL DATABASE CHECKS
SELECT DATABASE();
SHOW TABLES;
DESCRIBE Booking;
SHOW TRIGGERS;
SHOW FULL TABLES WHERE Table_type = 'VIEW';

SHOW PROCEDURE STATUS
WHERE Db = 'FlightBooking';

-- ============================================================
-- END OF FLIGHT RESERVATION SYSTEM SQL PROJECT
-- ============================================================

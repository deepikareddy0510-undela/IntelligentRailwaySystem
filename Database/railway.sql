```sql
-- ============================================================
-- INTELLIGENT RAILWAY RESERVATION & ROUTE MANAGEMENT SYSTEM
-- MySQL Database
-- ============================================================

-- Create database
CREATE DATABASE IF NOT EXISTS railway_management;

USE railway_management;


-- ============================================================
-- 1. USERS
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ============================================================
-- 2. STATIONS
-- ============================================================

CREATE TABLE IF NOT EXISTS stations (
    station_id INT AUTO_INCREMENT PRIMARY KEY,
    station_code VARCHAR(10) UNIQUE NOT NULL,
    station_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL
);


-- ============================================================
-- 3. TRAINS
-- ============================================================

CREATE TABLE IF NOT EXISTS trains (
    train_id INT AUTO_INCREMENT PRIMARY KEY,
    train_number VARCHAR(20) UNIQUE NOT NULL,
    train_name VARCHAR(120) NOT NULL,
    train_type VARCHAR(50) NOT NULL,

    source_station_id INT NOT NULL,
    destination_station_id INT NOT NULL,

    departure_time TIME NOT NULL,
    arrival_time TIME NOT NULL,

    total_seats INT DEFAULT 0,

    FOREIGN KEY (source_station_id)
        REFERENCES stations(station_id),

    FOREIGN KEY (destination_station_id)
        REFERENCES stations(station_id)
);


-- ============================================================
-- 4. ROUTES
-- ============================================================

CREATE TABLE IF NOT EXISTS routes (
    route_id INT AUTO_INCREMENT PRIMARY KEY,

    train_id INT NOT NULL,
    station_id INT NOT NULL,

    stop_number INT NOT NULL,

    arrival_time TIME,
    departure_time TIME,

    distance_km DECIMAL(8,2),

    FOREIGN KEY (train_id)
        REFERENCES trains(train_id)
        ON DELETE CASCADE,

    FOREIGN KEY (station_id)
        REFERENCES stations(station_id)
        ON DELETE CASCADE,

    UNIQUE (train_id, stop_number)
);


-- ============================================================
-- 5. PASSENGERS
-- ============================================================

CREATE TABLE IF NOT EXISTS passengers (
    passenger_id INT AUTO_INCREMENT PRIMARY KEY,

    user_id INT,

    passenger_name VARCHAR(100) NOT NULL,
    age INT NOT NULL,

    gender ENUM('Male', 'Female', 'Other') NOT NULL,

    FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE SET NULL
);


-- ============================================================
-- 6. BOOKINGS
-- ============================================================

CREATE TABLE IF NOT EXISTS bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,

    pnr VARCHAR(20) UNIQUE NOT NULL,

    user_id INT,
    passenger_id INT NOT NULL,
    train_id INT NOT NULL,

    from_station_id INT NOT NULL,
    to_station_id INT NOT NULL,

    journey_date DATE NOT NULL,

    travel_class VARCHAR(30) NOT NULL,

    passenger_count INT NOT NULL DEFAULT 1,

    booking_status ENUM(
        'CONFIRMED',
        'CANCELLED',
        'WAITING'
    ) DEFAULT 'CONFIRMED',

    fare DECIMAL(10,2) DEFAULT 0.00,

    booked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE SET NULL,

    FOREIGN KEY (passenger_id)
        REFERENCES passengers(passenger_id)
        ON DELETE CASCADE,

    FOREIGN KEY (train_id)
        REFERENCES trains(train_id),

    FOREIGN KEY (from_station_id)
        REFERENCES stat
```

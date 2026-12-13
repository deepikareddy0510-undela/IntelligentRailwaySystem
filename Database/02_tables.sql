USE railway_management;

-- ============================================
-- 1. USERS TABLE
-- ============================================

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15),
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ============================================
-- 2. STATIONS TABLE
-- ============================================

CREATE TABLE stations (
    station_id INT AUTO_INCREMENT PRIMARY KEY,
    station_code VARCHAR(10) NOT NULL UNIQUE,
    station_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL
);


-- ============================================
-- 3. TRAINS TABLE
-- ============================================

CREATE TABLE trains (
    train_id INT AUTO_INCREMENT PRIMARY KEY,
    train_number VARCHAR(10) NOT NULL UNIQUE,
    train_name VARCHAR(100) NOT NULL,
    train_type VARCHAR(50) NOT NULL,
    total_seats INT NOT NULL CHECK (total_seats > 0)
);


-- ============================================
-- 4. ROUTES TABLE
-- ============================================

CREATE TABLE routes (
    route_id INT AUTO_INCREMENT PRIMARY KEY,
    source_station_id INT NOT NULL,
    destination_station_id INT NOT NULL,
    distance_km DECIMAL(8,2) NOT NULL CHECK (distance_km > 0),

    FOREIGN KEY (source_station_id)
        REFERENCES stations(station_id),

    FOREIGN KEY (destination_station_id)
        REFERENCES stations(station_id)
);


-- ============================================
-- 5. SCHEDULES TABLE
-- ============================================

CREATE TABLE schedules (
    schedule_id INT AUTO_INCREMENT PRIMARY KEY,
    train_id INT NOT NULL,
    route_id INT NOT NULL,
    departure_time TIME NOT NULL,
    arrival_time TIME NOT NULL,
    travel_date DATE NOT NULL,

    FOREIGN KEY (train_id)
        REFERENCES trains(train_id),

    FOREIGN KEY (route_id)
        REFERENCES routes(route_id)
);


-- ============================================
-- 6. PASSENGERS TABLE
-- ============================================

CREATE TABLE passengers (
    passenger_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL CHECK (age > 0 AND age <= 120),
    gender VARCHAR(20) NOT NULL,
    phone VARCHAR(15)
);


-- ============================================
-- 7. BOOKINGS TABLE
-- ============================================

CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    schedule_id INT NOT NULL,
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL CHECK (total_amount >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED',

    FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    FOREIGN KEY (schedule_id)
        REFERENCES schedules(schedule_id)
);


-- ============================================
-- 8. BOOKING_PASSENGERS TABLE
-- ============================================

CREATE TABLE booking_passengers (
    booking_passenger_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    passenger_id INT NOT NULL,
    seat_number VARCHAR(20),
    fare DECIMAL(10,2) NOT NULL CHECK (fare >= 0),

    FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
        ON DELETE CASCADE,

    FOREIGN KEY (passenger_id)
        REFERENCES passengers(passenger_id)
);


-- ============================================
-- 9. PAYMENTS TABLE
-- ============================================

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    payment_method VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'SUCCESS',

    FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
);
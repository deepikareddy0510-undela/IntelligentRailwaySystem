USE railway_management;

-- USERS
INSERT INTO users (name, email, phone, password) VALUES
('Deepika', 'deepika@gmail.com', '9876543210', '12345'),
('Prem', 'prem@gmail.com', '9876543211', '12345'),
('Ananya', 'ananya@gmail.com', '9876543212', '12345');

-- STATIONS
INSERT INTO stations (station_code, station_name, city, state) VALUES
('SBC', 'KSR Bengaluru City Junction', 'Bengaluru', 'Karnataka'),
('MAS', 'Chennai Central', 'Chennai', 'Tamil Nadu'),
('NDLS', 'New Delhi Railway Station', 'New Delhi', 'Delhi'),
('HYB', 'Hyderabad Deccan', 'Hyderabad', 'Telangana'),
('MYS', 'Mysuru Junction', 'Mysuru', 'Karnataka');

-- TRAINS
INSERT INTO trains (train_number, train_name, train_type, total_seats) VALUES
('12627', 'Karnataka Express', 'Express', 1200),
('12608', 'Lalbagh Express', 'Express', 1000),
('12785', 'Kacheguda Express', 'Superfast', 1100),
('12951', 'Mumbai Rajdhani', 'Rajdhani', 800);

-- ROUTES
INSERT INTO routes (source_station_id, destination_station_id, distance_km) VALUES
(1, 2, 362.00),
(1, 3, 2150.00),
(1, 4, 570.00),
(1, 5, 140.00);

-- SCHEDULES
INSERT INTO schedules
(train_id, route_id, departure_time, arrival_time, travel_date)
VALUES
(1, 2, '19:20:00', '10:30:00', '2026-10-05'),
(2, 1, '06:00:00', '11:00:00', '2026-10-06'),
(3, 3, '21:00:00', '07:30:00', '2026-10-07'),
(4, 2, '20:00:00', '08:00:00', '2026-10-08');

-- PASSENGERS
INSERT INTO passengers (name, age, gender, phone) VALUES
('Deepika', 21, 'Female', '9876543210'),
('Prem', 25, 'Male', '9876543211'),
('Ananya', 22, 'Female', '9876543212');
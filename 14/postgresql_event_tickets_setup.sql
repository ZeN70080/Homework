-- PostgreSQL Database Setup for Event Ticket Sales (Aiven Compatible)
-- Create tables and insert test data

-- Drop existing tables if they exist
DROP TABLE IF EXISTS tickets CASCADE;
DROP TABLE IF EXISTS events CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Create users table
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20)
);

-- Create events table
CREATE TABLE events (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    date DATE NOT NULL,
    venue VARCHAR(200) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

-- Create tickets table
CREATE TABLE tickets (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    event_id INTEGER NOT NULL,
    purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    quantity INTEGER NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (event_id) REFERENCES events(id)
);

-- Insert test data into users table
INSERT INTO users (name, email, phone) VALUES 
('John Smith', 'john.smith@email.com', '+380501234567'),
('Mary Johnson', 'mary.johnson@email.com', '+380672345678'),
('David Brown', 'david.brown@email.com', '+380633456789'),
('Sarah Wilson', 'sarah.wilson@email.com', '+380934567890'),
('Michael Davis', 'michael.davis@email.com', '+380504567891'),
('Emily Miller', 'emily.miller@email.com', '+380675678902'),
('James Garcia', 'james.garcia@email.com', '+380936789013'),
('Lisa Anderson', 'lisa.anderson@email.com', '+380507890124'),
('Robert Taylor', 'robert.taylor@email.com', '+380638901235'),
('Jennifer Thomas', 'jennifer.thomas@email.com', '+380939012346');

-- Insert test data into events table
INSERT INTO events (name, date, venue, price) VALUES 
('Rock Concert', '2024-06-15', 'National Stadium', 350.00),
('Jazz Festival', '2024-07-20', 'Opera House', 280.00),
('Comedy Show', '2024-08-10', 'Comedy Club', 150.00),
('Theater Play', '2024-09-05', 'Drama Theater', 420.00),
('Electronic Music Festival', '2024-10-12', 'Arena', 550.00),
('Classical Concert', '2024-11-08', 'Philharmonic Hall', 380.00),
('Stand-up Night', '2024-12-01', 'Comedy Club', 180.00),
('Pop Concert', '2025-01-20', 'National Stadium', 650.00),
('Ballet Performance', '2025-02-14', 'Opera House', 320.00),
('Rock Festival', '2025-03-15', 'Arena', 750.00);

-- Insert test data into tickets table
INSERT INTO tickets (user_id, event_id, quantity) VALUES 
(1, 1, 2),  -- John Smith - Rock Concert (2 tickets)
(1, 5, 1),  -- John Smith - Electronic Music Festival (1 ticket)
(2, 2, 1),  -- Mary Johnson - Jazz Festival (1 ticket)
(3, 1, 1),  -- David Brown - Rock Concert (1 ticket)
(4, 4, 3),  -- Sarah Wilson - Theater Play (3 tickets)
(5, 5, 2),  -- Michael Davis - Electronic Music Festival (2 tickets)
(6, 3, 1),  -- Emily Miller - Comedy Show (1 ticket)
(7, 6, 1),  -- James Garcia - Classical Concert (1 ticket)
(8, 8, 2),  -- Lisa Anderson - Pop Concert (2 tickets)
(9, 9, 1),  -- Robert Taylor - Ballet Performance (1 ticket)
(10, 10, 4), -- Jennifer Thomas - Rock Festival (4 tickets)
(2, 4, 1),  -- Mary Johnson - Theater Play (1 ticket)
(3, 7, 1),  -- David Brown - Stand-up Night (1 ticket)
(4, 8, 1),  -- Sarah Wilson - Pop Concert (1 ticket)
(5, 10, 3), -- Michael Davis - Rock Festival (3 tickets)
(6, 1, 1),  -- Emily Miller - Rock Concert (1 ticket)
(7, 2, 2),  -- James Garcia - Jazz Festival (2 tickets)
(8, 5, 1),  -- Lisa Anderson - Electronic Music Festival (1 ticket)
(9, 6, 1),  -- Robert Taylor - Classical Concert (1 ticket)
(10, 9, 2); -- Jennifer Thomas - Ballet Performance (2 tickets)

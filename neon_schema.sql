-- ========================================================
-- SMART FLEET (LogiFleet) - Neon DB Schema & Seed Script
-- Compatible with PostgreSQL 15, 16, 17 on Neon DB
-- ========================================================

-- 1. Authentication Service: users table
CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'USER'
);

-- 2. Vehicle Service: vehicle table
CREATE TABLE IF NOT EXISTS vehicle (
    id BIGSERIAL PRIMARY KEY,
    vehicle_number VARCHAR(100) NOT NULL,
    type VARCHAR(50),
    driver VARCHAR(100),
    status VARCHAR(50) DEFAULT 'AVAILABLE'
);

-- 3. Trip Service: trip table
CREATE TABLE IF NOT EXISTS trip (
    id BIGSERIAL PRIMARY KEY,
    vehicle_number VARCHAR(100) NOT NULL,
    driver VARCHAR(100),
    source VARCHAR(255),
    destination VARCHAR(255),
    status VARCHAR(50) DEFAULT 'SCHEDULED'
);

-- 4. Maintenance Service: maintenance table
CREATE TABLE IF NOT EXISTS maintenance (
    id BIGSERIAL PRIMARY KEY,
    vehicle_number VARCHAR(100) NOT NULL,
    maintenance_date VARCHAR(50),
    description TEXT,
    cost DOUBLE PRECISION DEFAULT 0.0,
    status VARCHAR(50) DEFAULT 'PENDING'
);

-- Sample Seed Data (Optional)
-- Note: Passwords should be BCrypt hashed when registered via /auth/register
INSERT INTO vehicle (vehicle_number, type, driver, status)
VALUES 
    ('FL-101', 'TRUCK', 'John Doe', 'AVAILABLE'),
    ('FL-102', 'VAN', 'Jane Smith', 'ON_TRIP')
ON CONFLICT DO NOTHING;

INSERT INTO trip (vehicle_number, driver, source, destination, status)
VALUES 
    ('FL-102', 'Jane Smith', 'New York, NY', 'Philadelphia, PA', 'IN_PROGRESS')
ON CONFLICT DO NOTHING;

INSERT INTO maintenance (vehicle_number, maintenance_date, description, cost, status)
VALUES 
    ('FL-101', '2026-11-20', 'Oil filter change and brake inspection', 250.00, 'COMPLETED')
ON CONFLICT DO NOTHING;

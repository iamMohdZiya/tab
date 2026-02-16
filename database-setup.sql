-- Mednet Labs Training Assignment - Database Setup Script
-- Database: seventab
-- Execute this script in MySQL before running the application

-- Create database if not exists
CREATE DATABASE IF NOT EXISTS seventab;
USE seventab;

-- Drop existing table if you want fresh start (uncomment if needed)
-- DROP TABLE IF EXISTS prefix_master;

-- Create prefix_master table
CREATE TABLE IF NOT EXISTS prefix_master (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    prefix_name VARCHAR(50) NOT NULL,
    gender VARCHAR(20),
    prefix_of VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Clear existing data (uncomment if you want fresh data)
-- DELETE FROM prefix_master;

-- Insert sample data (use INSERT IGNORE to avoid duplicates)
INSERT IGNORE INTO prefix_master (id, prefix_name, gender, prefix_of) VALUES
(1, 'Mr.', 'Male', 'Person'),
(2, 'Mrs.', 'Female', 'Married Person'),
(3, 'Ms.', 'Female', 'Person'),
(4, 'Dr.', 'Neutral', 'Doctor'),
(5, 'Prof.', 'Neutral', 'Professor'),
(6, 'Rev.', 'Neutral', 'Reverend'),
(7, 'Master', 'Male', 'Young Boy'),
(8, 'Miss', 'Female', 'Unmarried Person');

-- Verify data
SELECT COUNT(*) as total_records FROM prefix_master;
SELECT * FROM prefix_master ORDER BY id;

-- Show table structure
DESCRIBE prefix_master;

-- Grant privileges if needed (adjust username/password as needed)
-- Make sure your applicationContext.xml has matching credentials
-- GRANT ALL PRIVILEGES ON seventab.* TO 'root'@'localhost' IDENTIFIED BY 'root123';
-- FLUSH PRIVILEGES;

-- ============================================
-- STAFF DIRECTORY TABLE (Tab 3)
-- ============================================

-- Create staff_directory table
CREATE TABLE IF NOT EXISTS staff_directory (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    staff_code VARCHAR(50) NOT NULL,
    user_type VARCHAR(20),
    phone VARCHAR(20),
    dept VARCHAR(100),
    status VARCHAR(50),
    joining_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert sample data for staff directory
INSERT INTO staff_directory (name, staff_code, user_type, phone, dept, status, joining_date) VALUES
('Ms. ABEENA JOSEPH', 'M11352', 'Staff', '0000000000', 'NURSING', 'Confirmed', '2022-01-01'),
('Dr. ABHIJITH PB', 'M11326', 'Doctor', '0000000000', 'RADIATION ONCOLOGY', 'Confirmed', '2022-01-19'),
('Mr. ABHIJITH VP', 'S53011', 'Staff', '0000000000', 'OUTSOURCE MAINTENANCE', 'Trainee', NULL),
('Dr. ABHISHEK JAIN', 'S50001', 'Doctor', '0000000000', 'ULTRASOUND', 'Confirmed', '2022-01-01'),
('Dr. ABHISHEK VAIDYA', 'CONSAB3461', 'Consultant', '9960880354', 'SURGICAL ONCOLOGY', 'Confirmed', NULL),
('Mr. ABHISHEK VAIDYA1', 'CONSAB34611', 'Consultant', '9960880354', 'SURGICAL ONCOLOGY', 'Confirmed', NULL),
('Mr. ABHISHEK VAIDYA2', 'CONSAB34612', 'Consultant', '9960880354', 'SURGICAL ONCOLOGY', 'Confirmed', NULL),
('Mrs. ABIGAIL GUPTA', '112345678', 'Consultant', '1234123412', 'NURSING', 'Regular', '2023-09-03'),
('Mr. ABIN DEV T', 'M11535', 'Staff', '0000000000', 'INSURANCE', 'Confirmed', '2022-08-05'),
('Mr. ABIN JOSE', '007', 'Staff', '0000000000', 'PHYSIOTHERAPY', 'Confirmed', '2021-07-15'),
('Mr. ABIN JOSE2', '00722', 'Staff', '0000000000', 'PHYSIOTHERAPY', 'Confirmed', '2021-07-15'),
('Mr. ABIN K', 'S50005', 'Staff', '0000000000', 'ATTENDER', 'Probationary', NULL),
('Mr. ABIN SURI', 'M12', 'Staff', '0000000000', 'RADIOLOGY', 'Confirmed', NULL),
('Mr. ABINAAA2 DEV T', 'M11535222', 'Staff', '0000000000', 'INSURANCE', 'Trainee', '2022-08-05'),
('Dr. ABRAHAM KHAN', 'M11738', 'Staff', '0000000000', 'PATHOLOGY', 'Contract', '2023-02-01'),
('Ms. ZARA ALI', 'Z100', 'Staff', '1234567890', 'IT', 'Confirmed', '2023-05-01'),
('Dr. YASH MALHOTRA', 'Y200', 'Doctor', '9876543210', 'CARDIOLOGY', 'Confirmed', '2022-06-10'),
('Mr. XAVIER P', 'X300', 'Consultant', '5555555555', 'NEUROLOGY', 'Contract', '2023-08-20'),
('Mrs. VIJAYALAKSHMI', 'V400', 'Staff', '4444444444', 'NURSING', 'Confirmed', '2021-12-12'),
('Dr. UMA SHANKAR', 'U500', 'Doctor', '3333333333', 'ORTHO', 'Confirmed', '2022-02-14'),
('Mr. TARUN KUMAR', 'T600', 'Staff', '2222222222', 'PHARMACY', 'Trainee', '2023-11-01'),
('Ms. SARA JONES', 'S700', 'Staff', '1111111111', 'FRONT OFFICE', 'Confirmed', '2022-05-05'),
('Dr. RAHUL DRAVID', 'R800', 'Doctor', '0000000000', 'PEDIATRICS', 'Confirmed', '2021-09-09'),
('Mr. QUINCY ADAMS', 'Q900', 'Consultant', '9999999999', 'UROLOGY', 'Regular', '2024-01-01'),
('Mrs. PRIYA SHARMA', 'P1000', 'Staff', '8888888888', 'HR', 'Confirmed', '2023-03-15'),
('Dr. OMAR ABDULLAH', 'O1100', 'Doctor', '7777777777', 'ENT', 'Confirmed', '2022-04-18');

-- Verify staff directory data
SELECT COUNT(*) as total_staff_records FROM staff_directory;
SELECT * FROM staff_directory ORDER BY id LIMIT 5;

-- Verification queries
SELECT 'Database setup completed successfully!' as Status;

-- CureConnect Database Schema
CREATE DATABASE IF NOT EXISTS cureconnect;
USE cureconnect;

-- Users table (patients, doctors, admin)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    role ENUM('PATIENT', 'DOCTOR', 'ADMIN', 'PHARMACIST', 'LAB_TECHNICIAN') NOT NULL DEFAULT 'PATIENT',
    patient_type ENUM('OPD', 'IPD') DEFAULT 'OPD',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- Specializations
CREATE TABLE IF NOT EXISTS specializations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    icon VARCHAR(50)
);

-- Doctors table
CREATE TABLE IF NOT EXISTS doctors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    specialization_id INT NOT NULL,
    qualification VARCHAR(200),
    experience_years INT DEFAULT 0,
    consultation_fee DECIMAL(10,2) DEFAULT 0.00,
    bio TEXT,
    profile_image VARCHAR(255),
    rating DECIMAL(3,2) DEFAULT 0.00,
    total_reviews INT DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (specialization_id) REFERENCES specializations(id)
);

-- Doctor availability schedule
CREATE TABLE IF NOT EXISTS doctor_availability (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    day_of_week ENUM('MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY','SATURDAY','SUNDAY') NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    slot_duration_minutes INT DEFAULT 30,
    is_available BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE
);

-- Appointments
CREATE TABLE IF NOT EXISTS appointments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status ENUM('PENDING','CONFIRMED','CANCELLED','COMPLETED') DEFAULT 'PENDING',
    reason TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

-- Medical reports
CREATE TABLE IF NOT EXISTS medical_reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    diagnosis TEXT,
    prescription TEXT,
    report_date DATE NOT NULL,
    file_name VARCHAR(255),
    file_path VARCHAR(500),
    blood_pressure VARCHAR(20),
    temperature DECIMAL(4,1),
    weight DECIMAL(5,1),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id),
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

-- Bills table
CREATE TABLE IF NOT EXISTS bills (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    appointment_id INT,
    subtotal DECIMAL(10,2) DEFAULT 0.00,
    tax DECIMAL(10,2) DEFAULT 0.00,
    discount DECIMAL(10,2) DEFAULT 0.00,
    net_amount DECIMAL(10,2) DEFAULT 0.00,
    payment_status ENUM('PENDING', 'PAID') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);

-- Pharmacy Orders table
CREATE TABLE IF NOT EXISTS pharmacy_orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    report_id INT NOT NULL,
    patient_id INT NOT NULL,
    status ENUM('PENDING', 'DISPENSED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (report_id) REFERENCES medical_reports(id),
    FOREIGN KEY (patient_id) REFERENCES users(id)
);

-- Lab Tests table
CREATE TABLE IF NOT EXISTS lab_tests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    report_id INT NOT NULL,
    patient_id INT NOT NULL,
    test_name VARCHAR(200) NOT NULL,
    result TEXT,
    status ENUM('PENDING', 'COMPLETED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (report_id) REFERENCES medical_reports(id),
    FOREIGN KEY (patient_id) REFERENCES users(id)
);

-- Seed data
INSERT INTO specializations (name, description, icon) VALUES
('Cardiology', 'Heart and cardiovascular diseases', 'heart'),
('Neurology', 'Brain and nervous system disorders', 'brain'),
('Orthopedics', 'Bone, joint and muscle conditions', 'bone'),
('Dermatology', 'Skin, hair and nail conditions', 'skin'),
('Pediatrics', 'Medical care for infants and children', 'child'),
('General Medicine', 'Primary healthcare and general wellness', 'stethoscope'),
('Ophthalmology', 'Eye and vision care', 'eye'),
('Psychiatry', 'Mental health and behavioral conditions', 'mental');

-- Admin user (password: admin123)
INSERT INTO users (full_name, email, password, phone, role) VALUES
('Admin User', 'admin@cureconnect.com', '$2a$12$TVm.hMth/U3UUbyKg2TKLOjwHgQrl/2.6Jl6fk26BlQpEczYSCB2W', '9999999999', 'ADMIN');

-- Sample doctor users (password: doctor123)
INSERT INTO users (full_name, email, password, phone, role) VALUES
('Dr. Arjun Sharma', 'arjun.sharma@cureconnect.com', '$2a$12$Mcx7dpxTuyXbvyFgRkLytOCsQCDZW.KihEyQh4tdn9NmdMzfuMq/O', '9876543210', 'DOCTOR'),
('Dr. Priya Mehta', 'priya.mehta@cureconnect.com', '$2a$12$Mcx7dpxTuyXbvyFgRkLytOCsQCDZW.KihEyQh4tdn9NmdMzfuMq/O', '9876543211', 'DOCTOR'),
('Dr. Rahul Verma', 'rahul.verma@cureconnect.com', '$2a$12$Mcx7dpxTuyXbvyFgRkLytOCsQCDZW.KihEyQh4tdn9NmdMzfuMq/O', '9876543212', 'DOCTOR');

-- Sample doctors
INSERT INTO doctors (user_id, specialization_id, qualification, experience_years, consultation_fee, bio, rating) VALUES
(2, 1, 'MBBS, MD - Cardiology, AIIMS Delhi', 12, 800.00, 'Specialist in interventional cardiology with 12 years of experience treating complex heart conditions.', 4.8),
(3, 2, 'MBBS, DM - Neurology, PGI Chandigarh', 8, 700.00, 'Expert neurologist specializing in stroke management and epilepsy treatment.', 4.6),
(4, 6, 'MBBS, MD - General Medicine', 5, 500.00, 'Experienced general physician providing comprehensive primary healthcare.', 4.5);

-- Doctor availability
INSERT INTO doctor_availability (doctor_id, day_of_week, start_time, end_time) VALUES
(1, 'MONDAY', '09:00:00', '17:00:00'),
(1, 'WEDNESDAY', '09:00:00', '17:00:00'),
(1, 'FRIDAY', '09:00:00', '13:00:00'),
(2, 'TUESDAY', '10:00:00', '18:00:00'),
(2, 'THURSDAY', '10:00:00', '18:00:00'),
(3, 'MONDAY', '08:00:00', '16:00:00'),
(3, 'TUESDAY', '08:00:00', '16:00:00'),
(3, 'WEDNESDAY', '08:00:00', '16:00:00'),
(3, 'THURSDAY', '08:00:00', '16:00:00'),
(3, 'FRIDAY', '08:00:00', '16:00:00');

-- Sample patient (password: patient123)
INSERT INTO users (full_name, email, password, phone, role) VALUES
('Raj Kumar', 'raj.kumar@gmail.com', '$2a$12$iudkWU7CsJrRYFd/fhZr7OhgbigZN.aDqSnQ3LOETkupjmhAnBJCW', '9812345678', 'PATIENT');

-- Pharmacist user (password: admin123)
INSERT INTO users (full_name, email, password, phone, role) VALUES
('Pharmacist User', 'pharmacist@cureconnect.com', '$2a$12$TVm.hMth/U3UUbyKg2TKLOjwHgQrl/2.6Jl6fk26BlQpEczYSCB2W', '9876000001', 'PHARMACIST');

-- Lab Technician user (password: admin123)
INSERT INTO users (full_name, email, password, phone, role) VALUES
('Lab Technician', 'lab@cureconnect.com', '$2a$12$TVm.hMth/U3UUbyKg2TKLOjwHgQrl/2.6Jl6fk26BlQpEczYSCB2W', '9876000002', 'LAB_TECHNICIAN');

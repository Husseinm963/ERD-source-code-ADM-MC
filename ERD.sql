CREATE DATABASE IF NOT EXISTS hospital_erd_db;
USE hospital_erd_db;

-- 1. إنشاء جدول الموظفين (طاقم العمل) أولاً لأنه جدول مستقل
CREATE TABLE staff (
    staff_id INT(11) NOT NULL AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('Doctor', 'Nurse', 'Receptionist', 'Admin') NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (staff_id),
    INDEX idx_staff_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. إنشاء جدول المرضى الأساسي
CREATE TABLE patients (
    national_id VARCHAR(20) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    contact_info VARCHAR(100) DEFAULT NULL,
    registration_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    registration_status ENUM('Active', 'Pending', 'Archived', 'Suspended') NOT NULL DEFAULT 'Active',
    PRIMARY KEY (national_id),
    INDEX idx_patient_name (full_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. إنشاء جدول سجلات الطوارئ المرتبط بالمرضى
CREATE TABLE emergency_logs (
    temp_id INT(11) NOT NULL AUTO_INCREMENT,
    arrival_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    condition_summary TEXT NOT NULL,
    converted_national_id VARCHAR(20) DEFAULT NULL,
    status ENUM('Critical', 'Stable', 'Transferred', 'Discharged') NOT NULL,
    PRIMARY KEY (temp_id),
    CONSTRAINT fk_emergency_patients 
        FOREIGN KEY (converted_national_id) REFERENCES patients (national_id) 
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. إنشاء جدول ملفات المخاطر الطبية للمرضى
CREATE TABLE risk_profiles (
    profile_id INT(11) NOT NULL AUTO_INCREMENT,
    patient_id VARCHAR(20) NOT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') DEFAULT NULL,
    allergies TEXT DEFAULT NULL,
    chronic_diseases TEXT DEFAULT NULL,
    PRIMARY KEY (profile_id),
    CONSTRAINT fk_risk_patients 
        FOREIGN KEY (patient_id) REFERENCES patients (national_id) 
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. إنشاء جدول عمليات التنويم/القبول (يربط المريض بالموظف)
CREATE TABLE admissions (
    admission_id INT(11) NOT NULL AUTO_INCREMENT,
    patient_id VARCHAR(20) NOT NULL,
    staff_id INT(11) NOT NULL,
    admission_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    assigned_department ENUM('Emergency', 'ICU', 'Pediatrics', 'General', 'Cardiology') NOT NULL,
    PRIMARY KEY (admission_id),
    CONSTRAINT fk_admissions_patients 
        FOREIGN KEY (patient_id) REFERENCES patients (national_id) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_admissions_staff 
        FOREIGN KEY (staff_id) REFERENCES staff (staff_id) 
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. إنشاء جدول الأكواد الطبية المرتبط بعمليات القبول
CREATE TABLE medical_codes (
    entry_id INT(11) NOT NULL AUTO_INCREMENT,
    admission_id INT(11) NOT NULL,
    icd_10_code VARCHAR(50) NOT NULL,
    diagnosis_description TEXT DEFAULT NULL,
    PRIMARY KEY (entry_id),
    CONSTRAINT fk_medical_codes_admissions 
        FOREIGN KEY (admission_id) REFERENCES admissions (admission_id) 
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
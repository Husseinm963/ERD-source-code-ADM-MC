CREATE DATABASE IF NOT EXISTS hospital_erd_db;
USE hospital_erd_db;

-- 2. جدول الموظفين (Staff)
CREATE TABLE Staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('Receptionist', 'Doctor', 'Admin') NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

-- 3. جدول المرضى (Patients)
CREATE TABLE Patients (
    national_id VARCHAR(20) PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female') NOT NULL,
    contact_info VARCHAR(100),
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 4. جدول ملف المخاطر (Risk Profiles)
CREATE TABLE Risk_Profiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id VARCHAR(20) UNIQUE NOT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    allergies TEXT NOT NULL,
    chronic_diseases TEXT,
    FOREIGN KEY (patient_id) REFERENCES Patients(national_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 5. جدول سجلات الطوارئ (Emergency Logs)
CREATE TABLE Emergency_Logs (
    temp_id INT AUTO_INCREMENT PRIMARY KEY,
    arrival_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    condition_summary TEXT,
    converted_national_id VARCHAR(20) NULL,
    status ENUM('Active_Temp', 'Converted_To_Permanent') DEFAULT 'Active_Temp',
    FOREIGN KEY (converted_national_id) REFERENCES Patients(national_id)
) ENGINE=InnoDB;

-- 6. جدول القبول (Admissions)
CREATE TABLE Admissions (
    admission_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id VARCHAR(20) NOT NULL,
    staff_id INT NOT NULL,
    admission_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    assigned_department ENUM('Emergency', 'Surgery', 'Wards', 'ICU') NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES Patients(national_id),
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id)
) ENGINE=InnoDB;

-- 7. جدول الترميز الطبي (Medical Codes)
CREATE TABLE Medical_Codes (
    entry_id INT AUTO_INCREMENT PRIMARY KEY,
    admission_id INT NOT NULL,
    icd_10_code VARCHAR(50) NOT NULL,
    diagnosis_description TEXT,
    FOREIGN KEY (admission_id) REFERENCES Admissions(admission_id) ON DELETE CASCADE
) ENGINE=InnoDB;
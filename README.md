# Aaryan_2510993537_G-10

# MEDI-X – Patient Health Management System

## Project Overview

MEDI-X is a database management system designed to manage and organize hospital and patient information efficiently. It provides a centralized relational database for storing patient details, doctor information, appointments, medical records, diagnoses, prescriptions, laboratory reports, and payment details.

The project focuses on maintaining data accuracy, consistency, and relationships between different hospital entities using MySQL.

## Database Structure

The MEDI-X database consists of the following 11 tables:

| Table | Purpose |
|---|---|
| Department | Stores hospital department details. |
| Doctor | Maintains doctor information and specialization. |
| Patient | Stores patient personal information. |
| Appointment | Manages patient appointments with doctors. |
| Medical_Record | Stores patient medical history and allergies. |
| Diagnosis | Maintains diagnosis details and notes. |
| Prescription | Stores prescriptions issued by doctors. |
| Medication | Maintains medication information. |
| Prescription_Item | Connects prescriptions with medications and their dosage details. |
| Lab_Report | Stores patient laboratory test details and results. |
| Payment | Maintains appointment payment information. |

## Key Functionalities

- **Patient Management:** Stores and organizes patient information and medical history.
- **Doctor Management:** Maintains doctor details, specializations, departments, and availability.
- **Appointment Management:** Handles appointment scheduling and prevents duplicate doctor time slots.
- **Medical Records:** Maintains allergies, blood groups, medical history, and diagnoses.
- **Prescription Management:** Records prescribed medications, dosage, frequency, and duration.
- **Laboratory Management:** Tracks patient tests, results, and report status.
- **Payment Management:** Records appointment payments and transaction references.

## DBMS Concepts Implemented

- **ER Modelling:** Defines entities, attributes, primary keys, and relationships between hospital components.
- **Normalization:** Organizes database relations to reduce redundancy and maintain data consistency.
- **Constraints:** Uses PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, DEFAULT, and CHECK constraints.
- **Joins:** Combines information from related tables to generate meaningful reports.
- **Stored Procedures:** Automates appointment booking and appointment payment recording.
- **Stored Functions:** Calculates patient age and counts medication items in a prescription.
- **Triggers:** Validates doctor availability before appointment insertion and checks appointment status during updates.
- **Cursors:** Generates patient appointment summaries and identifies patients with pending laboratory reports.
- **Transactions:** Uses START TRANSACTION, COMMIT, and ROLLBACK to manage database operations.

## Stored Programs

### Stored Procedures
1. `sp_book_appointment()` – Validates patient and doctor details before booking an appointment.
2. `sp_record_appointment_payment()` – Validates appointment and payment details before recording payment.

### Stored Functions
1. `fn_patient_age()` – Calculates a patient's age using their date of birth.
2. `fn_prescription_item_count()` – Returns the number of medication items in a prescription.

### Cursors
1. `sp_cursor_patient_appointment_summary()` – Generates the total appointment count for each patient.
2. `sp_cursor_pending_lab_followup()` – Identifies patients whose laboratory reports are pending.

### Triggers
1. `trg_appointment_before_insert` – Prevents appointments from being booked with inactive or invalid doctors.
2. `trg_appointment_before_update` – Ensures that only valid appointment statuses are accepted.

## Project Outcome

MEDI-X demonstrates how relational database management concepts can be applied to a real-world hospital management scenario. It provides structured data storage, maintains relationships between hospital entities, enforces data integrity, and automates important operations through SQL programming.

## Technology Used

- MySQL
- MySQL Workbench
- Structured Query Language (SQL)

## Project File

- `project.sql` – Contains database creation, table definitions, constraints, sample data, stored procedures, functions, cursors, triggers, testing statements, and verification queries.

---

**MEDI-X – Organizing Healthcare Data Through Database Management.**

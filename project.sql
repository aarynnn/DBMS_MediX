/*
===============================================================================
MEDI-X PATIENT HEALTH MANAGEMENT SYSTEM
===============================================================================
*/

create database if not exists medix;
use medix;

/* ============================================================================
   PHASE III — DATABASE TABLES
============================================================================ */

create table if not exists department (
    department_id int auto_increment primary key,
    department_name varchar(100) not null unique,
    location varchar(100)
);

create table if not exists doctor (
    doctor_id int auto_increment primary key,
    doctor_name varchar(100) not null,
    specialization varchar(100),
    phone varchar(15),
    email varchar(100) unique,
    department_id int,
    availability_status varchar(20) default 'Active',
    constraint fk_doctor_department
        foreign key (department_id)
        references department(department_id),
    constraint chk_doctor_status
        check (availability_status in ('Active', 'Inactive'))
);

create table if not exists patient (
    patient_id int auto_increment primary key,
    patient_name varchar(100) not null,
    date_of_birth date,
    gender varchar(20),
    phone varchar(15),
    email varchar(100) unique,
    address varchar(255)
);

create table if not exists appointment (
    appointment_id int auto_increment primary key,
    patient_id int not null,
    doctor_id int not null,
    appointment_date date not null,
    appointment_time time not null,
    appointment_type varchar(50),
    reason varchar(255),
    status varchar(20) default 'Scheduled',
    constraint fk_appointment_patient
        foreign key (patient_id)
        references patient(patient_id),
    constraint fk_appointment_doctor
        foreign key (doctor_id)
        references doctor(doctor_id),
    constraint uq_doctor_slot
        unique (doctor_id, appointment_date, appointment_time),
    constraint chk_appointment_status
        check (status in ('Scheduled', 'Completed', 'Cancelled', 'No-Show'))
);

create table if not exists medical_record (
    medical_record_id int auto_increment primary key,
    patient_id int not null unique,
    blood_group varchar(5),
    allergies text,
    medical_history text,
    constraint fk_record_patient
        foreign key (patient_id)
        references patient(patient_id)
);

create table if not exists diagnosis (
    diagnosis_id int auto_increment primary key,
    medical_record_id int not null,
    diagnosis_date date,
    diagnosis_details text,
    notes text,
    constraint fk_diagnosis_record
        foreign key (medical_record_id)
        references medical_record(medical_record_id)
);

create table if not exists prescription (
    prescription_id int auto_increment primary key,
    appointment_id int not null unique,
    doctor_id int not null,
    prescription_date date not null,
    instructions text,
    constraint fk_prescription_appointment
        foreign key (appointment_id)
        references appointment(appointment_id),
    constraint fk_prescription_doctor
        foreign key (doctor_id)
        references doctor(doctor_id)
);

create table if not exists medication (
    medication_id int auto_increment primary key,
    medication_name varchar(100) not null,
    description text
);

create table if not exists prescription_item (
    prescription_item_id int auto_increment primary key,
    prescription_id int not null,
    medication_id int not null,
    dosage varchar(100),
    frequency varchar(100),
    duration varchar(100),
    constraint fk_item_prescription
        foreign key (prescription_id)
        references prescription(prescription_id),
    constraint fk_item_medication
        foreign key (medication_id)
        references medication(medication_id),
    constraint uq_prescription_medication
        unique (prescription_id, medication_id)
);

create table if not exists lab_report (
    lab_report_id int auto_increment primary key,
    patient_id int not null,
    test_name varchar(100) not null,
    test_date date not null,
    result text,
    report_status varchar(30) default 'Pending',
    constraint fk_lab_patient
        foreign key (patient_id)
        references patient(patient_id)
);

create table if not exists payment (
    payment_id int auto_increment primary key,
    appointment_id int not null unique,
    amount decimal(10,2) not null,
    payment_date datetime default current_timestamp,
    payment_method varchar(30),
    transaction_reference varchar(100) unique,
    constraint fk_payment_appointment
        foreign key (appointment_id)
        references appointment(appointment_id),
    constraint chk_payment_amount
        check (amount > 0)
);

/* ============================================================================
   SAMPLE DATA
   Run these INSERT statements only once on a fresh database.
============================================================================ */

insert into department (department_name, location)
values ('Cardiology', 'Block A');

insert into doctor
(doctor_name, specialization, phone, email, department_id, availability_status)
values
('Riya Sharma', 'Cardiologist', '9876543210',
 'riya@medix.com', 1, 'Active');

insert into patient
(patient_name, date_of_birth, gender, phone, email, address)
values
('Aman Kumar', '2002-05-15', 'Male',
 '9876501234', 'aman@example.com', 'Rajpura, Punjab');

insert into appointment
(patient_id, doctor_id, appointment_date, appointment_time,
 appointment_type, reason, status)
values
(1, 1, '2026-11-20', '10:00:00',
 'Consultation', 'Regular checkup', 'Scheduled');

insert into medical_record
(patient_id, blood_group, allergies, medical_history)
values
(1, 'O+', 'None', 'No major medical history');

insert into diagnosis
(medical_record_id, diagnosis_date, diagnosis_details, notes)
values
(1, '2026-11-20', 'General health checkup', 'Routine examination');

insert into prescription
(appointment_id, doctor_id, prescription_date, instructions)
values
(1, 1, '2026-11-20', 'Take medicines as prescribed');

insert into medication (medication_name, description)
values ('Paracetamol', 'Used for pain and fever');

insert into prescription_item
(prescription_id, medication_id, dosage, frequency, duration)
values
(1, 1, '500 mg', 'Twice daily', '3 days');

insert into lab_report
(patient_id, test_name, test_date, result, report_status)
values
(1, 'Blood Test', '2026-11-20', 'Awaiting report', 'Pending');

insert into payment
(appointment_id, amount, payment_method, transaction_reference)
values
(1, 500.00, 'UPI', 'MEDIX-INITIAL-001');


/* ============================================================================
   PHASE IV — TWO CURSOR PROGRAMS
============================================================================ */

delimiter $$

/* CURSOR PROGRAM 1:
   Generates a summary of appointments for each patient.
*/

create procedure sp_cursor_patient_appointment_summary()
begin
    declare v_done int default 0;
    declare v_patient_id int;
    declare v_patient_name varchar(100);
    declare v_total_appointments int;

    declare cur_patient cursor for
        select p.patient_id, p.patient_name,
               count(a.appointment_id)
        from patient p
        left join appointment a
            on p.patient_id = a.patient_id
        group by p.patient_id, p.patient_name;

    declare continue handler for not found
        set v_done = 1;

    declare exit handler for sqlexception
    begin
        drop temporary table if exists patient_appointment_summary;
        resignal;
    end;

    drop temporary table if exists patient_appointment_summary;

    create temporary table patient_appointment_summary (
        patient_id int,
        patient_name varchar(100),
        total_appointments int
    );

    open cur_patient;

    read_loop: loop
        fetch cur_patient
        into v_patient_id, v_patient_name, v_total_appointments;

        if v_done = 1 then
            leave read_loop;
        end if;

        insert into patient_appointment_summary
        values (v_patient_id, v_patient_name, v_total_appointments);
    end loop;

    close cur_patient;

    select * from patient_appointment_summary;
end$$


/* CURSOR PROGRAM 2:
   Finds patients having pending laboratory reports.
*/

create procedure sp_cursor_pending_lab_followup()
begin
    declare v_done int default 0;
    declare v_patient_id int;
    declare v_patient_name varchar(100);
    declare v_test_name varchar(100);
    declare v_test_date date;

    declare cur_pending cursor for
        select p.patient_id, p.patient_name,
               l.test_name, l.test_date
        from patient p
        inner join lab_report l
            on p.patient_id = l.patient_id
        where l.report_status = 'Pending';

    declare continue handler for not found
        set v_done = 1;

    declare exit handler for sqlexception
    begin
        drop temporary table if exists pending_lab_followup;
        resignal;
    end;

    drop temporary table if exists pending_lab_followup;

    create temporary table pending_lab_followup (
        patient_id int,
        patient_name varchar(100),
        test_name varchar(100),
        test_date date
    );

    open cur_pending;

    read_loop: loop
        fetch cur_pending
        into v_patient_id, v_patient_name, v_test_name, v_test_date;

        if v_done = 1 then
            leave read_loop;
        end if;

        insert into pending_lab_followup
        values (v_patient_id, v_patient_name, v_test_name, v_test_date);
    end loop;

    close cur_pending;

    select * from pending_lab_followup;
end$$


/* ============================================================================
   PHASE IV — TWO STORED PROCEDURES
============================================================================ */

/* STORED PROCEDURE 1:
   Books an appointment after validating patient and doctor details.
*/

create procedure sp_book_appointment(
    in p_patient_id int,
    in p_doctor_id int,
    in p_appointment_date date,
    in p_appointment_time time,
    in p_appointment_type varchar(50),
    in p_reason varchar(255),
    out p_appointment_id int
)
begin
    declare v_patient_count int default 0;
    declare v_doctor_count int default 0;
    declare v_doctor_status varchar(20);

    declare exit handler for 1062
    begin
        rollback;
        signal sqlstate '45000'
            set message_text = 'Appointment slot is already booked.';
    end;

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    set p_appointment_id = null;

    select count(*)
    into v_patient_count
    from patient
    where patient_id = p_patient_id;

    if v_patient_count = 0 then
        signal sqlstate '45000'
            set message_text = 'Patient does not exist.';
    end if;

    select count(*), max(availability_status)
    into v_doctor_count, v_doctor_status
    from doctor
    where doctor_id = p_doctor_id;

    if v_doctor_count = 0 then
        signal sqlstate '45000'
            set message_text = 'Doctor does not exist.';
    end if;

    if v_doctor_status <> 'Active' then
        signal sqlstate '45000'
            set message_text = 'Doctor is not currently active.';
    end if;

    if p_appointment_date is null
       or p_appointment_date < curdate()
       or p_appointment_time is null then
        signal sqlstate '45000'
            set message_text = 'Invalid appointment date or time.';
    end if;

    start transaction;

    insert into appointment
    (patient_id, doctor_id, appointment_date, appointment_time,
     appointment_type, reason, status)
    values
    (p_patient_id, p_doctor_id, p_appointment_date, p_appointment_time,
     p_appointment_type, p_reason, 'Scheduled');

    set p_appointment_id = last_insert_id();

    commit;
end$$


/* STORED PROCEDURE 2:
   Records payment for an appointment.
*/

create procedure sp_record_appointment_payment(
    in p_appointment_id int,
    in p_amount decimal(10,2),
    in p_payment_method varchar(30),
    in p_transaction_reference varchar(100),
    out p_payment_id int
)
begin
    declare v_appointment_count int default 0;

    declare exit handler for 1062
    begin
        rollback;
        signal sqlstate '45000'
            set message_text = 'Payment already exists or transaction reference is duplicated.';
    end;

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    set p_payment_id = null;

    select count(*)
    into v_appointment_count
    from appointment
    where appointment_id = p_appointment_id;

    if v_appointment_count = 0 then
        signal sqlstate '45000'
            set message_text = 'Appointment does not exist.';
    end if;

    if p_amount is null or p_amount <= 0 then
        signal sqlstate '45000'
            set message_text = 'Payment amount must be greater than zero.';
    end if;

    if p_payment_method is null or p_payment_method = '' then
        signal sqlstate '45000'
            set message_text = 'Payment method is required.';
    end if;

    start transaction;

    insert into payment
    (appointment_id, amount, payment_method, transaction_reference)
    values
    (p_appointment_id, p_amount, p_payment_method,
     p_transaction_reference);

    set p_payment_id = last_insert_id();

    commit;
end$$


/* ============================================================================
   PHASE IV — TWO STORED FUNCTIONS
============================================================================ */

/* FUNCTION 1:
   Calculates the age of a patient.
*/

create function fn_patient_age(
    p_patient_id int,
    p_as_of_date date
)
returns int
reads sql data
begin
    declare v_dob date;
    declare v_age int;

    select date_of_birth
    into v_dob
    from patient
    where patient_id = p_patient_id;

    if v_dob is null then
        signal sqlstate '45000'
            set message_text = 'Patient not found or date of birth is missing.';
    end if;

    if p_as_of_date is null or p_as_of_date < v_dob then
        signal sqlstate '45000'
            set message_text = 'Invalid age calculation date.';
    end if;

    set v_age = timestampdiff(year, v_dob, p_as_of_date);

    return v_age;
end$$


/* FUNCTION 2:
   Counts the number of medication items in a prescription.
*/

create function fn_prescription_item_count(
    p_prescription_id int
)
returns int
reads sql data
begin
    declare v_count int default 0;
    declare v_prescription_exists int default 0;

    select count(*)
    into v_prescription_exists
    from prescription
    where prescription_id = p_prescription_id;

    if v_prescription_exists = 0 then
        signal sqlstate '45000'
            set message_text = 'Prescription does not exist.';
    end if;

    select count(*)
    into v_count
    from prescription_item
    where prescription_id = p_prescription_id;

    return v_count;
end$$


/* ============================================================================
   PHASE IV — TWO TRIGGERS
============================================================================ */

/* TRIGGER 1:
   Prevents appointment booking with an inactive or invalid doctor.
*/

create trigger trg_appointment_before_insert
before insert on appointment
for each row
begin
    declare v_status varchar(20);

    declare continue handler for not found
        set v_status = null;

    select availability_status
    into v_status
    from doctor
    where doctor_id = new.doctor_id;

    if v_status is null then
        signal sqlstate '45000'
            set message_text = 'Doctor does not exist.';
    end if;

    if v_status <> 'Active' then
        signal sqlstate '45000'
            set message_text = 'Cannot book appointment with inactive doctor.';
    end if;
end$$


/* TRIGGER 2:
   Validates appointment status whenever an appointment is updated.
*/

create trigger trg_appointment_before_update
before update on appointment
for each row
begin
    if new.status not in
       ('Scheduled', 'Completed', 'Cancelled', 'No-Show') then
        signal sqlstate '45000'
            set message_text = 'Invalid appointment status.';
    end if;
end$$

delimiter ;


/* ============================================================================
   PHASE IV — TESTING THE STORED PROGRAMS
============================================================================ */

/* Test Cursor Program 1 */
call sp_cursor_patient_appointment_summary();

/* Test Cursor Program 2 */
call sp_cursor_pending_lab_followup();

/* Test Stored Procedure 1 */
set @new_appointment_id = null;

call sp_book_appointment(
    1,
    1,
    '2027-01-15',
    '11:30:00',
    'Consultation',
    'Routine follow-up',
    @new_appointment_id
);

select @new_appointment_id as new_appointment_id;

/* Test Stored Procedure 2 */
set @payment_id = null;

call sp_record_appointment_payment(
    @new_appointment_id,
    700.00,
    'UPI',
    'MEDIX-PH4-TXN-001',
    @payment_id
);

select @payment_id as new_payment_id;

/* Test Function 1 */
select fn_patient_age(1, curdate()) as patient_age;

/* Test Function 2 */
select fn_prescription_item_count(1) as prescription_item_count;

/* Test Trigger 1: Valid appointment insertion */
insert into appointment
(patient_id, doctor_id, appointment_date, appointment_time,
 appointment_type, reason, status)
values
(1, 1, '2027-01-16', '12:00:00',
 'Consultation', 'Trigger test', 'Scheduled');

/* Test Trigger 2: Valid appointment status update */
update appointment
set status = 'Completed'
where appointment_id = 1;


/* ============================================================================
   FINAL VERIFICATION QUERIES
============================================================================ */

/* Display all tables */
show tables;

/* Display patient details */
select * from patient;

/* Display doctor details */
select * from doctor;

/* Display appointment details */
select * from appointment;

/* Display medical records */
select * from medical_record;

/* Display diagnosis details */
select * from diagnosis;

/* Display prescriptions */
select * from prescription;

/* Display medication details */
select * from medication;

/* Display prescription items */
select * from prescription_item;

/* Display laboratory reports */
select * from lab_report;

/* Display payment details */
select * from payment;

/* Display appointment report with patient and doctor names */
select
    a.appointment_id,
    p.patient_name,
    d.doctor_name,
    a.appointment_date,
    a.appointment_time,
    a.appointment_type,
    a.status
from appointment a
inner join patient p
    on a.patient_id = p.patient_id
inner join doctor d
    on a.doctor_id = d.doctor_id;

/* Display payment report */
select
    pay.payment_id,
    p.patient_name,
    a.appointment_id,
    pay.amount,
    pay.payment_method,
    pay.payment_date
from payment pay
inner join appointment a
    on pay.appointment_id = a.appointment_id
inner join patient p
    on a.patient_id = p.patient_id;

/* Display all stored procedures */
show procedure status
where db = 'MediX';

/* Display all stored functions */
show function status
where db = 'MediX';

/* Display all triggers */
show triggers from medix;
-- schema.sql: run this FIRST on the `sql` database, then the seed script.
-- Built from the Go structs in models\*.go and the columns used by the seed.
--
-- WARNING: the DROP section below deletes these tables and types if they exist.
-- Fine on a fresh dev database; never run it where you have data you want to keep.

-- ---------- reset (makes the script re-runnable) ----------
DROP TABLE IF EXISTS course_registration, student_courses, lecturers, students,
                     admin, courses, departments, faculties CASCADE;
DROP TYPE IF EXISTS student_status, student_level, semester, admin_role, application_status;

-- ---------- enums (values copied from models\enums.go) ----------
CREATE TYPE student_status AS ENUM ('active', 'graduated', 'suspended', 'dropped_out', 'expelled');
CREATE TYPE student_level  AS ENUM ('100', '200', '300', '400', '500');
CREATE TYPE semester       AS ENUM ('first', 'second', 'summer');
CREATE TYPE admin_role     AS ENUM ('hod', 'faculty_officer', 'dean', 'registrar', 'super_admin');
CREATE TYPE application_status AS ENUM ('pending', 'approved', 'rejected');

-- ---------- tables (parents before children) ----------
CREATE TABLE faculties (
    faculty_id   SERIAL PRIMARY KEY,
    faculty_name TEXT NOT NULL UNIQUE,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE departments (
    department_id   SERIAL PRIMARY KEY,
    faculty_id      INT  NOT NULL REFERENCES faculties(faculty_id),
    department_name TEXT NOT NULL,
    department_code TEXT NOT NULL UNIQUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE admin (
    admin_id      SERIAL PRIMARY KEY,
    username      TEXT NOT NULL UNIQUE,
    email         TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role          admin_role NOT NULL,
    department_id INT REFERENCES departments(department_id),  
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE students (
    id             SERIAL PRIMARY KEY,
    students_id    TEXT NOT NULL UNIQUE,            
    first_name     TEXT NOT NULL,
    last_name      TEXT NOT NULL,
    date_of_birth  DATE,
    department_id  INT NOT NULL REFERENCES departments(department_id),
    level          student_level  NOT NULL,
    status         student_status NOT NULL DEFAULT 'active',
    admission_year INT NOT NULL,
    gender         TEXT CHECK (gender IN ('male', 'female')),
    email          TEXT UNIQUE,
    password_hash  TEXT NOT NULL,
    cgpa           NUMERIC(3,2) NOT NULL DEFAULT 0 CHECK (cgpa >= 0 AND cgpa <= 5),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE courses (
    course_id     SERIAL PRIMARY KEY,
    department_id INT  NOT NULL REFERENCES departments(department_id),
    course_code   TEXT NOT NULL UNIQUE,
    course_title  TEXT NOT NULL,
    credit_units  INT  NOT NULL CHECK (credit_units > 0),
    level         INT  NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE lecturers (
    lecturer_id   SERIAL PRIMARY KEY,
    staff_id      TEXT NOT NULL UNIQUE,
    first_name    TEXT NOT NULL,
    last_name     TEXT NOT NULL,
    department_id INT  NOT NULL REFERENCES departments(department_id),
    email         TEXT UNIQUE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE student_courses (
    id               SERIAL PRIMARY KEY,
    student_id       TEXT NOT NULL REFERENCES students(students_id) ON DELETE CASCADE,
    course_id        INT  NOT NULL REFERENCES courses(course_id),
    academic_session TEXT NOT NULL,                 
    score            NUMERIC(5,2),
    grade            TEXT,
    assigned_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (student_id, course_id, academic_session)
);

CREATE TABLE course_registration (
    registration_id  SERIAL PRIMARY KEY,
    student_id       TEXT NOT NULL REFERENCES students(students_id) ON DELETE CASCADE,
    course_id        INT  NOT NULL REFERENCES courses(course_id),
    academic_session TEXT NOT NULL,
    applied_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    reviewed_at      TIMESTAMPTZ,
    reviewed_by      INT REFERENCES admin(admin_id),
    status           application_status NOT NULL DEFAULT 'pending',
    UNIQUE (student_id, course_id, academic_session)
);

-- ---------- indexes for the common lookups ----------
CREATE INDEX idx_students_department      ON students(department_id);
CREATE INDEX idx_courses_department       ON courses(department_id);
CREATE INDEX idx_student_courses_student  ON student_courses(student_id);
CREATE INDEX idx_registration_student     ON course_registration(student_id);
CREATE INDEX idx_registration_status      ON course_registration(status);
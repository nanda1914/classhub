-- ClassHub — esquema inicial MySQL 8.0+
-- Dados de estudantes são sensíveis: use contas de banco com privilégio mínimo e backups protegidos.
CREATE DATABASE IF NOT EXISTS classhub CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE classhub;

CREATE TABLE IF NOT EXISTS users (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(140) NOT NULL,
    email VARCHAR(254) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ativo',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT ck_users_role CHECK (role IN ('aluno','professor','gestor','responsavel')),
    CONSTRAINT ck_users_status CHECK (status IN ('ativo','inativo')),
    INDEX ix_users_role (role),
    INDEX ix_users_status (status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS classrooms (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(60) NOT NULL,
    shift VARCHAR(30) NOT NULL,
    room VARCHAR(20) NULL,
    academic_year SMALLINT NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_classroom_year UNIQUE (name, academic_year),
    INDEX ix_classrooms_active_year (active, academic_year)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS teachers (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    specialty VARCHAR(120) NOT NULL,
    CONSTRAINT uq_teachers_user UNIQUE (user_id),
    CONSTRAINT fk_teachers_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS students (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    classroom_id INT NOT NULL,
    birth_date DATE NULL,
    enrollment_code VARCHAR(40) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_students_user UNIQUE (user_id),
    CONSTRAINT uq_students_enrollment_code UNIQUE (enrollment_code),
    CONSTRAINT fk_students_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT,
    CONSTRAINT fk_students_classroom FOREIGN KEY (classroom_id) REFERENCES classrooms(id) ON DELETE RESTRICT,
    INDEX ix_students_classroom (classroom_id)
) ENGINE=InnoDB;

-- Relação muitos-para-muitos: um aluno pode ter mais de um responsável.
CREATE TABLE IF NOT EXISTS guardian_students (
    guardian_id INT NOT NULL,
    student_id INT NOT NULL,
    relationship_label VARCHAR(40) NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (guardian_id, student_id),
    CONSTRAINT fk_guardian_students_guardian FOREIGN KEY (guardian_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_guardian_students_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    INDEX ix_guardian_students_student (student_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS subjects (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    teacher_id INT NOT NULL,
    classroom_id INT NOT NULL,
    CONSTRAINT uq_subject_class_teacher UNIQUE (name, classroom_id, teacher_id),
    CONSTRAINT fk_subjects_teacher FOREIGN KEY (teacher_id) REFERENCES teachers(id) ON DELETE RESTRICT,
    CONSTRAINT fk_subjects_classroom FOREIGN KEY (classroom_id) REFERENCES classrooms(id) ON DELETE RESTRICT,
    INDEX ix_subjects_teacher (teacher_id),
    INDEX ix_subjects_classroom (classroom_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS grades (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    term TINYINT NOT NULL,
    value DECIMAL(5,2) NOT NULL,
    assessment_type VARCHAR(80) NOT NULL,
    graded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    graded_by INT NOT NULL,
    CONSTRAINT ck_grade_term CHECK (term BETWEEN 1 AND 4),
    CONSTRAINT ck_grade_value CHECK (value BETWEEN 0 AND 10),
    CONSTRAINT fk_grades_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT,
    CONSTRAINT fk_grades_subject FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE RESTRICT,
    CONSTRAINT fk_grades_user FOREIGN KEY (graded_by) REFERENCES users(id) ON DELETE RESTRICT,
    INDEX ix_grades_student_term (student_id, term),
    INDEX ix_grades_subject (subject_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS attendance (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    attendance_date DATE NOT NULL,
    status VARCHAR(12) NOT NULL,
    recorded_by INT NOT NULL,
    note VARCHAR(500) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_attendance_status CHECK (status IN ('presente','falta','atraso')),
    CONSTRAINT uq_attendance_student_subject_day UNIQUE (student_id, subject_id, attendance_date),
    CONSTRAINT fk_attendance_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_subject FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_user FOREIGN KEY (recorded_by) REFERENCES users(id) ON DELETE RESTRICT,
    INDEX ix_attendance_date_status (attendance_date, status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS announcements (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(180) NOT NULL,
    content TEXT NOT NULL,
    published_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    target VARCHAR(30) NOT NULL DEFAULT 'todos',
    author_id INT NOT NULL,
    CONSTRAINT ck_announcements_target CHECK (target IN ('todos','aluno','professor','gestor','responsavel')),
    CONSTRAINT fk_announcements_author FOREIGN KEY (author_id) REFERENCES users(id) ON DELETE RESTRICT,
    INDEX ix_announcements_target_published (target, published_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS requests (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    student_id INT NULL,
    request_type VARCHAR(30) NOT NULL,
    status VARCHAR(15) NOT NULL DEFAULT 'pendente',
    submitted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    related_date DATE NULL,
    note VARCHAR(1000) NULL,
    attachment_path VARCHAR(255) NULL,
    resolved_at DATETIME NULL,
    resolved_by INT NULL,
    CONSTRAINT ck_request_type CHECK (request_type IN ('atestado','declaracao','justificativa')),
    CONSTRAINT ck_request_status CHECK (status IN ('pendente','aprovado','negado')),
    CONSTRAINT fk_requests_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT,
    CONSTRAINT fk_requests_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT,
    CONSTRAINT fk_requests_resolver FOREIGN KEY (resolved_by) REFERENCES users(id) ON DELETE RESTRICT,
    INDEX ix_requests_status_submitted (status, submitted_at),
    INDEX ix_requests_user (user_id),
    INDEX ix_requests_student (student_id)
) ENGINE=InnoDB;


CREATE TABLE IF NOT EXISTS activities (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(180) NOT NULL,
    description TEXT NOT NULL,
    activity_type VARCHAR(20) NOT NULL,
    due_date DATE NULL,
    classroom_id INT NULL,
    created_by INT NOT NULL,
    published_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_activity_type CHECK (activity_type IN ('prova','tarefa','evento','reuniao','sem_aula')),
    CONSTRAINT fk_activities_classroom FOREIGN KEY (classroom_id) REFERENCES classrooms(id) ON DELETE RESTRICT,
    CONSTRAINT fk_activities_author FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE RESTRICT,
    INDEX ix_activities_active_due (active, due_date),
    INDEX ix_activities_classroom (classroom_id)
) ENGINE=InnoDB;

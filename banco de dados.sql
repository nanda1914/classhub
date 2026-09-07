CREATE DATABASE IF NOT EXISTS classhub;

USE classhub;

CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    perfil ENUM('aluno', 'professor', 'gestor') NOT NULL
);

CREATE TABLE IF NOT EXISTS turmas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL,
    turno VARCHAR(20) NOT NULL,
    sala VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS disciplinas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

INSERT IGNORE INTO usuarios (nome, email, senha, perfil)
VALUES
('Fernanda Silva', 'fernandasilva.smat@gmail.com', 'ilovesep1914', 'aluno'),
('Felipe dos Santos', 'felipebarboza@gmail.com', 'amopapaicris1985', 'aluno'),
('Diego Monteiro', 'diegomonteiro@email.com', '1930spfc', 'professor'),
('Iranete Lopes', 'iralopes@email.com', 'iranete123', 'gestor');

INSERT IGNORE INTO turmas (nome, turno, sala)
VALUES
('9º Ano A', 'Manhã', '204'),
('8º Ano B', 'Manhã', '108'),
('7º Ano C', 'Tarde', '302');

INSERT IGNORE INTO disciplinas (nome)
VALUES
('Português'),
('Matemática'),
('Ciências'),
('História'),
('Geografia');

SELECT * FROM usuarios;
SELECT * FROM turmas;
SELECT * FROM disciplinas;
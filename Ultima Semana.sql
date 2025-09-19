--
-- Projeto: Sistema de Gerenciamento de Biblioteca
-- Autor: Issufo Gulamo
-- Data: 19 de setembro de 2025
--
-- Descrição:
-- Este script cria um banco de dados relacional para gerenciar livros,
-- autores, membros e empréstimos de uma biblioteca. Ele define tabelas,
-- chaves primárias e estrangeiras, e insere dados de exemplo.
--

-- 1. Cria o banco de dados
CREATE DATABASE IF NOT EXISTS biblioteca;

-- Usa o banco de dados para todas as operações subsequentes
USE biblioteca;

-- 2. Criação das tabelas

CREATE TABLE Autores (
    autor_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    nacionalidade VARCHAR(100)
);

CREATE TABLE Livros (
    livro_id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(255) NOT NULL,
    ano_publicacao INT,
    isbn VARCHAR(17) UNIQUE NOT NULL
);

CREATE TABLE Membros (
    membro_id INT AUTO_INCREMENT PRIMARY KEY,
    primeiro_nome VARCHAR(100) NOT NULL,
    ultimo_nome VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    data_adesao DATE NOT NULL
);

CREATE TABLE Autores_Livros (
    livro_id INT,
    autor_id INT,
    PRIMARY KEY (livro_id, autor_id),
    FOREIGN KEY (livro_id) REFERENCES Livros(livro_id) ON DELETE CASCADE,
    FOREIGN KEY (autor_id) REFERENCES Autores(autor_id) ON DELETE CASCADE
);

CREATE TABLE Emprestimos (
    emprestimo_id INT AUTO_INCREMENT PRIMARY KEY,
    livro_id INT NOT NULL,
    membro_id INT NOT NULL,
    data_emprestimo DATE NOT NULL,
    data_devolucao DATE,
    FOREIGN KEY (livro_id) REFERENCES Livros(livro_id) ON DELETE RESTRICT,
    FOREIGN KEY (membro_id) REFERENCES Membros(membro_id) ON DELETE RESTRICT
);

-- 3. Inserção de dados nas tabelas

INSERT INTO Autores (nome, nacionalidade) VALUES
('Machado de Assis', 'Brasileira'),
('Clarice Lispector', 'Brasileira'),
('Gabriel García Márquez', 'Colombiana'),
('J.R.R. Tolkien', 'Britânica');

INSERT INTO Livros (titulo, ano_publicacao, isbn) VALUES
('Dom Casmurro', 1899, '978-85-8041-016-2'),
('Memórias Póstumas de Brás Cubas', 1881, '978-85-7902-699-0'),
('A Hora da Estrela', 1977, '978-85-325-1014-9'),
('Cem Anos de Solidão', 1967, '978-85-01-02988-5'),
('O Senhor dos Anéis: A Sociedade do Anel', 1954, '978-85-33-60580-0');

INSERT INTO Membros (primeiro_nome, ultimo_nome, email, data_adesao) VALUES
('Ana', 'Silva', 'ana.silva@email.com', '2024-01-15'),
('Bruno', 'Souza', 'bruno.souza@email.com', '2024-02-20'),
('Carlos', 'Ferreira', 'carlos.ferreira@email.com', '2024-03-10');

-- Relaciona autores com livros (Muitos para Muitos)
INSERT INTO Autores_Livros (livro_id, autor_id) VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 3),
(5, 4);

-- Registra empréstimos (Um para Muitos)
INSERT INTO Emprestimos (livro_id, membro_id, data_emprestimo, data_devolucao) VALUES
(1, 1, '2024-09-01', '2024-09-15'),
(3, 2, '2024-09-05', NULL),
(5, 1, '2024-09-10', '2024-09-20'),
(2, 3, '2024-09-12', NULL);

-- 4. Consultas de demonstração

-- Lista todos os livros com seus autores
SELECT L.titulo, A.nome AS autor
FROM Livros AS L
JOIN Autores_Livros AS AL ON L.livro_id = AL.livro_id
JOIN Autores AS A ON AL.autor_id = A.autor_id;

-- Mostra os membros e os livros que eles pegaram emprestados
SELECT M.primeiro_nome, M.ultimo_nome, L.titulo AS livro_emprestado, E.data_emprestimo, E.data_devolucao
FROM Membros AS M
JOIN Emprestimos AS E ON M.membro_id = E.membro_id
JOIN Livros AS L ON E.livro_id = L.livro_id
ORDER BY M.primeiro_nome;

-- Conta quantos livros cada autor tem na biblioteca
SELECT A.nome AS autor, COUNT(L.livro_id) AS total_de_livros
FROM Autores AS A
JOIN Autores_Livros AS AL ON A.autor_id = AL.autor_id
JOIN Livros AS L ON AL.livro_id = L.livro_id
GROUP BY A.nome
ORDER BY total_de_livros DESC;

-- Exibe os empréstimos que ainda não foram devolvidos
SELECT M.primeiro_nome, M.ultimo_nome, L.titulo AS livro_emprestado
FROM Emprestimos AS E
JOIN Membros AS M ON E.membro_id = M.membro_id
JOIN Livros AS L ON E.livro_id = L.livro_id
WHERE E.data_devolucao IS NULL;
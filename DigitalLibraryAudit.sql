-- Digital Library Audit
-- Local community college book loan tracking and penalty reporting
create database virtusa;
use virtusa; 
-- 1) Create Tables
CREATE TABLE Book (
    id INT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(150) NOT NULL,
    category VARCHAR(100) NOT NULL
);

CREATE TABLE Student (
    id INT PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    enrolled DATE NOT NULL
);

CREATE TABLE IssuedBooks (
    id INT PRIMARY KEY,
    book_id INT NOT NULL,
    student_id INT NOT NULL,
    issue_date DATE NOT NULL,
    return_date DATE NULL,
    FOREIGN KEY (book_id) REFERENCES Book(id),
    FOREIGN KEY (student_id) REFERENCES Student(id)
);

-- 2) Insert Sample Data
INSERT INTO Book (id, title, author, category) VALUES
(1, 'The Silent Spring', 'Rachel Carson', 'Science'),
(2, 'World History', 'Howard Zinn', 'History'),
(3, 'Intro to SQL', 'Jane Doe', 'Technology'),
(4, 'Modern Fiction', 'Ava Reid', 'Fiction'),
(5, 'Art of Photography', 'Mia Chen', 'Art');

INSERT INTO Student (id, name, enrolled) VALUES
(101, 'Maya Patel', '2022-08-22'),
(102, 'Noah Green', '2021-09-03'),
(103, 'Ariel Kim', '2023-01-10'),
(104, 'Omar Hassan', '2020-07-15'),
(105, 'Sofia Lee', '2024-02-08');

INSERT INTO IssuedBooks (id, book_id, student_id, issue_date, return_date) VALUES
(1001, 1, 101, '2026-03-10', NULL),
(1002, 2, 102, '2026-03-25', '2026-04-05'),
(1003, 3, 103, '2026-04-01', NULL),
(1004, 4, 104, '2026-03-01', NULL),
(1005, 5, 105, '2026-02-15', '2026-03-01');

-- 3) Overdue Books (More than 14 days, not returned)
SELECT
    s.id AS student_id,
    s.name,
    b.id AS book_id,
    b.title,
    l.issue_date,
    DATEDIFF(CURDATE(), l.issue_date) AS days_out
FROM IssuedBooks l
JOIN Student s ON l.student_id = s.id
JOIN Book b ON l.book_id = b.id
WHERE l.return_date IS NULL
  AND l.issue_date < DATE_SUB(CURDATE(), INTERVAL 14 DAY);

-- 4) Popular Categories (Most borrowed)
SELECT
    b.category,
    COUNT(*) AS borrow_count
FROM IssuedBooks l
JOIN Book b ON l.book_id = b.id
GROUP BY b.category
ORDER BY borrow_count DESC;

-- 5) Cleanup: Remove students with no loans in last 3 years
SET SQL_SAFE_UPDATES = 0;
DELETE FROM Student
WHERE id NOT IN (
    SELECT DISTINCT student_id
    FROM IssuedBooks
    WHERE issue_date >= DATE_SUB(CURDATE(), INTERVAL 3 YEAR)
);
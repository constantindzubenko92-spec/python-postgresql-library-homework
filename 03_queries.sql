-- 1. Усі книги.
SELECT id, title, author_id, isbn, publication_year, price, metadata
FROM books
ORDER BY title, id;

-- 2. Автори та їхні книги, включно з авторами без книг.
SELECT a.id AS author_id, a.first_name, a.last_name, b.title
FROM authors AS a
LEFT JOIN books AS b ON b.author_id = a.id
ORDER BY a.last_name, a.first_name, b.title, b.id;

-- 3. Книги конкретного автора. ID можна взяти з запиту 2.
SELECT b.id, b.title, b.isbn, b.publication_year
FROM books AS b
WHERE b.author_id = 1
ORDER BY b.publication_year, b.title;

-- 4. Книги, видані після 2020 року.
SELECT id, title, publication_year
FROM books
WHERE publication_year > 2020
ORDER BY publication_year, title, id;

-- 5. Читачі, які хоча б раз брали книгу.
SELECT r.id, r.first_name, r.last_name, r.email
FROM readers AS r
WHERE EXISTS (SELECT 1 FROM borrowings AS l WHERE l.reader_id = r.id)
ORDER BY r.last_name, r.first_name, r.id;

-- 6. Книги, які зараз у читачів.
SELECT b.id, b.title, r.first_name, r.last_name, l.borrowed_at
FROM borrowings AS l
JOIN books AS b ON b.id = l.book_id
JOIN readers AS r ON r.id = l.reader_id
WHERE l.returned_at IS NULL AND l.borrowed_at <= CURRENT_DATE
ORDER BY l.borrowed_at, b.title, b.id;

-- 7. Кількість книг кожного автора.
SELECT a.id, a.first_name, a.last_name, COUNT(b.id) AS book_count
FROM authors AS a
LEFT JOIN books AS b ON b.author_id = a.id
GROUP BY a.id, a.first_name, a.last_name
ORDER BY book_count DESC, a.last_name, a.first_name, a.id;

-- 8. Читачі з найбільшою кількістю видач. Усі лідери при нічиїй.
WITH readership AS (
    SELECT reader_id, COUNT(*) AS borrowing_count
    FROM borrowings
    GROUP BY reader_id
)
SELECT r.id, r.first_name, r.last_name, c.borrowing_count
FROM readership AS c
JOIN readers AS r ON r.id = c.reader_id
WHERE c.borrowing_count = (SELECT MAX(borrowing_count) FROM readership)
ORDER BY r.last_name, r.first_name, r.id;

-- 9. Книги, які ще жодного разу не видавалися.
SELECT b.id, b.title, b.isbn
FROM books AS b
WHERE NOT EXISTS (SELECT 1 FROM borrowings AS l WHERE l.book_id = b.id)
ORDER BY b.title, b.id;

-- 10. Незавершені видачі після 14 повних календарних днів.
SELECT b.title, r.first_name, r.last_name, l.borrowed_at,
       l.borrowed_at + 14 AS due_date,
       CURRENT_DATE - (l.borrowed_at + 14) AS days_overdue
FROM borrowings AS l
JOIN books AS b ON b.id = l.book_id
JOIN readers AS r ON r.id = l.reader_id
WHERE l.returned_at IS NULL AND l.borrowed_at < CURRENT_DATE - 14
ORDER BY days_overdue DESC, b.title, b.id;

-- Приклад видачі книги. Змініть ISBN та email на потрібні значення.
BEGIN;

INSERT INTO borrowings (book_id, reader_id, borrowed_at)
SELECT b.id, r.id, CURRENT_DATE
FROM books AS b
CROSS JOIN readers AS r
WHERE b.isbn = '9786170010148'
  AND r.email = 'yuliia.kravets@example.com'
ON CONFLICT (book_id) WHERE returned_at IS NULL DO NOTHING
RETURNING id, book_id, reader_id, borrowed_at, borrowed_at + 14 AS due_date;

COMMIT;

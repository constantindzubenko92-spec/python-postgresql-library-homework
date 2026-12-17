-- Run after 01_setup.sql and 02_seed.sql on a fresh test database.
BEGIN;

DO $$
DECLARE
    checked_book INTEGER;
    checked_reader INTEGER;
    new_loan INTEGER;
BEGIN
    IF current_database() <> 'library_db'
       OR (SELECT COUNT(*) FROM authors) <> 6
       OR (SELECT COUNT(*) FROM books) <> 15
       OR (SELECT COUNT(*) FROM readers) <> 7
       OR (SELECT COUNT(*) FROM borrowings) <> 12 THEN
        RAISE EXCEPTION 'Unexpected database or seed counts';
    END IF;

    IF (SELECT COUNT(*) FROM borrowings WHERE returned_at IS NULL) <> 5
       OR (SELECT COUNT(*) FROM borrowings
           WHERE returned_at IS NULL AND borrowed_at < CURRENT_DATE - 14) <> 2
       OR (SELECT COUNT(*) FROM books b
           WHERE NOT EXISTS (SELECT 1 FROM borrowings l WHERE l.book_id = b.id)) <> 4 THEN
        RAISE EXCEPTION 'Unexpected open, overdue or never-borrowed totals';
    END IF;

    IF to_regclass('public.books_isbn_key') IS NULL
       OR to_regclass('public.readers_email_key') IS NULL THEN
        RAISE EXCEPTION 'ISBN or email lookup index is missing';
    END IF;

    SELECT id INTO STRICT checked_book FROM books WHERE title = 'Малі міста України';
    SELECT id INTO STRICT checked_reader FROM readers WHERE email = 'yuliia.kravets@example.com';

    INSERT INTO borrowings (book_id, reader_id, borrowed_at)
    VALUES (checked_book, checked_reader, CURRENT_DATE)
    RETURNING id INTO new_loan;

    IF new_loan IS NULL THEN
        RAISE EXCEPTION 'RETURNING did not provide a borrowing ID';
    END IF;

    BEGIN
        INSERT INTO borrowings (book_id, reader_id, borrowed_at)
        VALUES (checked_book, checked_reader, CURRENT_DATE);
        RAISE EXCEPTION 'Duplicate open borrowing was accepted';
    EXCEPTION WHEN unique_violation THEN
        NULL;
    END;

    BEGIN
        INSERT INTO books (author_id, title, publication_year)
        SELECT id, 'Помилкове видання', 1000 FROM authors LIMIT 1;
        RAISE EXCEPTION 'Invalid publication year was accepted';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;

    BEGIN
        INSERT INTO borrowings (book_id, reader_id, borrowed_at, returned_at)
        VALUES (checked_book, checked_reader, CURRENT_DATE, CURRENT_DATE - 1);
        RAISE EXCEPTION 'A return before the borrowing date was accepted';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;
END $$;

ROLLBACK;

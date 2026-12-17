-- Fictional catalog and readers. Run once in a new library_db.
BEGIN;

CREATE TEMP TABLE seed_authors (
    seed_key INTEGER PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    birth_date DATE
) ON COMMIT DROP;

INSERT INTO seed_authors VALUES
    (1, 'Оксана', 'Левченко', '1978-04-15'),
    (2, 'Андрій', 'Савчук', '1985-09-02'),
    (3, 'Марія', 'Гордієнко', '1969-11-24'),
    (4, 'Тарас', 'Яремчук', '1990-01-30'),
    (5, 'Ірина', 'Дорош', '1982-06-17'),
    (6, 'Олег', 'Коваль', '1975-08-08');

INSERT INTO authors (first_name, last_name, birth_date)
SELECT first_name, last_name, birth_date FROM seed_authors ORDER BY seed_key;

INSERT INTO books (author_id, title, isbn, publication_year, price, metadata)
SELECT a.id, v.title, v.isbn, v.published, v.price,
       jsonb_build_object('language', 'uk', 'genre', v.genre, 'pages', v.pages)
FROM (VALUES
    (1, 'Станція над рікою',          '9786170010018', 2017, 285.00, 'роман',         264),
    (1, 'Листи з Подолу',             '9786170010025', 2021, 350.00, 'роман',         312),
    (1, 'Ранкові трамваї',            '9786170010032', 2024, 420.00, 'оповідання',    208),
    (2, 'Сліди на снігу',             '9786170010049', 2019, 310.00, 'детектив',      288),
    (2, 'Місто з відчиненими вікнами','9786170010056', 2022, 395.00, 'детектив',      340),
    (2, 'Код із порту',               '9786170010063', 2025, 460.00, 'детектив',      368),
    (3, 'Дім під каштаном',           '9786170010070', 2009, 240.00, 'роман',         320),
    (3, 'Вересень у саду',            '9786170010087', 2016, 290.00, 'оповідання',    192),
    (3, 'Сусідні балкони',            '9786170010094', 2023, 380.00, 'роман',         296),
    (4, 'Перший сигнал',              '9786170010100', 2020, 320.00, 'фантастика',    224),
    (4, 'За орбітою',                 '9786170010117', 2022, 405.00, 'фантастика',    348),
    (4, 'Тиха сторона Місяця',        '9786170010124', 2025, 480.00, 'фантастика',    400),
    (5, 'Стежки Карпат',              '9786170010131', 2018, 365.00, 'путівник',      256),
    (5, 'Водоспади й полонини',        '9786170010148', 2021, 450.00, 'путівник',      276),
    (5, 'Малі міста України',         '9786170010155', 2024, 510.00, 'путівник',      328)
) AS v(author_key, title, isbn, published, price, genre, pages)
JOIN seed_authors AS s ON s.seed_key = v.author_key
JOIN authors AS a USING (first_name, last_name, birth_date)
ORDER BY v.isbn;

INSERT INTO readers (first_name, last_name, email, registered_at) VALUES
    ('Наталія', 'Шевчук',   'nataliia.shevchuk@example.com',   CURRENT_TIMESTAMP - INTERVAL '365 days'),
    ('Максим',  'Бондар',   'maksym.bondar@example.com',       CURRENT_TIMESTAMP - INTERVAL '250 days'),
    ('Софія',   'Мельник',  'sofiia.melnyk@example.com',       CURRENT_TIMESTAMP - INTERVAL '180 days'),
    ('Дмитро',  'Ткаченко', 'dmytro.tkachenko@example.com',    CURRENT_TIMESTAMP - INTERVAL '150 days'),
    ('Анна',    'Романюк',  'anna.romaniuk@example.com',      CURRENT_TIMESTAMP - INTERVAL '120 days'),
    ('Владислав', 'Петренко', 'vladyslav.petrenko@example.com', CURRENT_TIMESTAMP - INTERVAL '90 days'),
    ('Юлія',    'Кравець',  'yuliia.kravets@example.com',      CURRENT_TIMESTAMP - INTERVAL '60 days');

INSERT INTO borrowings (book_id, reader_id, borrowed_at, returned_at)
SELECT b.id, r.id, CURRENT_DATE - v.borrowed_days, CURRENT_DATE - v.returned_days
FROM (VALUES
    ('9786170010018', 'nataliia.shevchuk@example.com', 60, 54),
    ('9786170010025', 'nataliia.shevchuk@example.com', 40, 35),
    ('9786170010032', 'nataliia.shevchuk@example.com', 18, NULL),
    ('9786170010049', 'maksym.bondar@example.com',     30, 21),
    ('9786170010056', 'maksym.bondar@example.com',      6, NULL),
    ('9786170010063', 'sofiia.melnyk@example.com',     40, 26),
    ('9786170010070', 'sofiia.melnyk@example.com',     17, NULL),
    ('9786170010087', 'dmytro.tkachenko@example.com',  26, 19),
    ('9786170010094', 'anna.romaniuk@example.com',     14, NULL),
    ('9786170010100', 'vladyslav.petrenko@example.com', 2, NULL),
    ('9786170010018', 'dmytro.tkachenko@example.com',  12, 4),
    ('9786170010117', 'anna.romaniuk@example.com',    35, 18)
) AS v(isbn, email, borrowed_days, returned_days)
JOIN books AS b ON b.isbn = v.isbn
JOIN readers AS r ON r.email = v.email
ORDER BY v.borrowed_days DESC;

COMMIT;

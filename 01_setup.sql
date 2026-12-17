-- Run with psql connected to the administrative database postgres.
\set ON_ERROR_STOP on
CREATE DATABASE library_db;
\connect library_db

BEGIN;

CREATE TABLE authors (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL CHECK (btrim(first_name) <> ''),
    last_name VARCHAR(50) NOT NULL CHECK (btrim(last_name) <> ''),
    birth_date DATE
);

CREATE TABLE books (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    author_id INTEGER NOT NULL REFERENCES authors(id),
    title VARCHAR(200) NOT NULL CHECK (btrim(title) <> ''),
    isbn VARCHAR(20) UNIQUE,
    publication_year INTEGER,
    price NUMERIC(10, 2),
    metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
    CONSTRAINT books_publication_year_check
        CHECK (publication_year BETWEEN 1450 AND EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER),
    CONSTRAINT books_price_check CHECK (price >= 0 AND price <> 'NaN'::NUMERIC),
    CONSTRAINT books_metadata_object_check CHECK (jsonb_typeof(metadata) = 'object')
);

CREATE TABLE readers (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL CHECK (btrim(first_name) <> ''),
    last_name VARCHAR(50) NOT NULL CHECK (btrim(last_name) <> ''),
    email VARCHAR(150) UNIQUE,
    registered_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE borrowings (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES books(id),
    reader_id INTEGER NOT NULL REFERENCES readers(id),
    borrowed_at DATE NOT NULL,
    returned_at DATE,
    CONSTRAINT borrowings_chronology_check CHECK (returned_at >= borrowed_at)
);

-- UNIQUE on books.isbn and readers.email creates the two search indexes.
CREATE INDEX books_author_idx ON books (author_id);
CREATE INDEX borrowings_book_idx ON borrowings (book_id);
CREATE INDEX borrowings_reader_idx ON borrowings (reader_id);
CREATE INDEX borrowings_active_date_idx ON borrowings (borrowed_at) WHERE returned_at IS NULL;

-- This catalog tracks one lendable copy per books row.
CREATE UNIQUE INDEX borrowings_one_active_per_book_idx
    ON borrowings (book_id) WHERE returned_at IS NULL;

COMMIT;

"""Insert a reader into library_db using a parameterized PostgreSQL query."""

import argparse
import os
import re
import sys

import psycopg


def person_name(value: str) -> str:
    name = value.strip()
    if not 1 <= len(name) <= 50 or any(ord(char) < 32 for char in name):
        raise argparse.ArgumentTypeError("Ім'я та прізвище мають містити 1–50 символів.")
    return name


def email_address(value: str) -> str:
    email = value.strip().lower()
    if len(email) > 150 or not re.fullmatch(r"[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+", email):
        raise argparse.ArgumentTypeError("Введіть коректну адресу email до 150 символів.")
    return email


def add_reader(conn, first_name: str, last_name: str, email: str) -> tuple:
    with conn.cursor() as cursor:
        cursor.execute(
            """
            INSERT INTO readers (first_name, last_name, email)
            VALUES (%s, %s, %s)
            RETURNING id, registered_at
            """,
            (first_name, last_name, email),
        )
        return cursor.fetchone()


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Додавання читача до library_db.")
    parser.add_argument("first_name", type=person_name)
    parser.add_argument("last_name", type=person_name)
    parser.add_argument("email", type=email_address)
    args = parser.parse_args(argv)

    try:
        # DATABASE_URL overrides libpq's PGHOST, PGPORT, PGUSER and other defaults.
        dsn = os.environ.get("DATABASE_URL")
        if dsn:
            connection = psycopg.connect(dsn, connect_timeout=5)
        else:
            connection = psycopg.connect(dbname=os.environ.get("PGDATABASE", "library_db"),
                                         connect_timeout=5)
        with connection:
            reader_id, registered_at = add_reader(
                connection, args.first_name, args.last_name, args.email
            )
    except psycopg.errors.UniqueViolation:
        print("Помилка: читач із цією адресою email уже існує.", file=sys.stderr)
        return 1
    except psycopg.Error as error:
        print(f"Помилка PostgreSQL: {error}", file=sys.stderr)
        return 1

    print(f"Додано читача #{reader_id} · {registered_at.isoformat()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

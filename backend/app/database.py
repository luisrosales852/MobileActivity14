# connection to postgres + helpers to run queries
# all queries use %s placeholders so user data never goes inside the SQL (no SQL injection)
import os

from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

pool = ConnectionPool(
    kwargs={
        "host": os.environ["DB_HOST"],
        "port": os.environ.get("DB_PORT", "5432"),
        "dbname": os.environ["DB_NAME"],
        "user": os.environ["DB_USER"],
        "password": os.environ["DB_PASSWORD"],
        "row_factory": dict_row,  # rows come back as dicts
    },
    open=True,
)


# returns all the rows
def fetch_all(query: str, params: tuple = ()) -> list[dict]:
    with pool.connection() as connection:
        return connection.execute(query, params).fetchall()


# returns one row, or None if there isn't one
def fetch_one(query: str, params: tuple = ()) -> dict | None:
    with pool.connection() as connection:
        return connection.execute(query, params).fetchone()


# for queries that don't return rows, returns how many rows changed
def execute(query: str, params: tuple = ()) -> int:
    with pool.connection() as connection:
        return connection.execute(query, params).rowcount

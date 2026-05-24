from typing import Optional

import psycopg2
import psycopg2.pool

from config.settings import DB_CONFIG, POOL_MIN_CONN, POOL_MAX_CONN

_pool: Optional[psycopg2.pool.SimpleConnectionPool] = None


def _get_pool() -> psycopg2.pool.SimpleConnectionPool:
    global _pool
    if _pool is None or _pool.closed:
        _pool = psycopg2.pool.SimpleConnectionPool(
            POOL_MIN_CONN,
            POOL_MAX_CONN,
            **DB_CONFIG,
        )
    return _pool


def get_connection():
    return _get_pool().getconn()


def release_connection(conn) -> None:
    _get_pool().putconn(conn)


def execute_query(conn, query: str, params=None) -> list:
    with conn.cursor() as cur:
        cur.execute(query, params)
        if cur.description is None:
            return []
        columns = [desc[0] for desc in cur.description]
        return [dict(zip(columns, row)) for row in cur.fetchall()]


def close_pool() -> None:
    global _pool
    if _pool and not _pool.closed:
        _pool.closeall()
        _pool = None

"""Check application table conventions against a migrated SQLite database (read-only)."""
import argparse
from pathlib import Path
import sqlite3


def check_schema(conn):
    """Return violations in user-defined tables of the main database."""
    failures = []
    tables = conn.execute(
        "SELECT name FROM pragma_table_list WHERE schema = 'main' AND type = 'table' "
        "AND name NOT GLOB 'sqlite_*' ORDER BY name"
    )
    for (table,) in tables:
        columns = list(conn.execute("SELECT name, pk FROM pragma_table_info(?)", (table,)))
        names = {name.lower() for name, _ in columns}
        primary = [name.lower() for name, rank in sorted(columns, key=lambda c: c[1]) if rank]
        if not primary:
            failures.append(f"{table}: missing primary key")
        for name in sorted({"created_at", "updated_at", "is_deleted"} - names):
            failures.append(f"{table}: missing {name}")

        indexes = [primary]
        for (index,) in conn.execute(
            "SELECT name FROM pragma_index_list(?) WHERE partial = 0", (table,)
        ):
            indexes.append([
                (name or "").lower() for (name,) in conn.execute(
                    "SELECT name FROM pragma_index_info(?) ORDER BY seqno", (index,)
                )
            ])
        foreign_keys = {}
        for key, column in conn.execute(
            'SELECT id, "from" FROM pragma_foreign_key_list(?) ORDER BY id, seq', (table,)
        ):
            foreign_keys.setdefault(key, []).append(column.lower())
        for columns in foreign_keys.values():
            if not any(set(index[:len(columns)]) == set(columns) for index in indexes):
                failures.append(f"{table}: missing index for {', '.join(columns)}")
    return failures


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("database", type=Path)
    args = parser.parse_args()
    conn = sqlite3.connect(args.database.resolve().as_uri() + "?mode=ro", uri=True)
    try:
        problems = check_schema(conn)
    finally:
        conn.close()
    for problem in problems:
        print(problem)
    raise SystemExit(int(bool(problems)))

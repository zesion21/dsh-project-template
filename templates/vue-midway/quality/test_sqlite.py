import runpy
import sqlite3
import unittest
from pathlib import Path

check_schema = runpy.run_path(str(Path(__file__).with_name("check-sqlite.py")))["check_schema"]


class SchemaTests(unittest.TestCase):
    def test_missing_fields(self):
        with sqlite3.connect(":memory:") as conn:
            conn.execute("CREATE TABLE sample (value TEXT)")
            self.assertEqual(len(check_schema(conn)), 4)

    def test_foreign_key_index(self):
        with sqlite3.connect(":memory:") as conn:
            conn.executescript("""
                CREATE TABLE parent (a, b, created_at, updated_at, is_deleted, PRIMARY KEY(a,b));
                CREATE TABLE child (id INTEGER PRIMARY KEY, x, y, created_at, updated_at, is_deleted,
                                    FOREIGN KEY(x,y) REFERENCES parent(a,b));
                CREATE INDEX incomplete ON child(x);
                CREATE INDEX partial ON child(x,y) WHERE is_deleted = 0;
            """)
            self.assertEqual(check_schema(conn), ["child: missing index for x, y"])
            conn.execute("CREATE INDEX complete ON child(y,x)")
            self.assertEqual(check_schema(conn), [])


if __name__ == "__main__":
    unittest.main()

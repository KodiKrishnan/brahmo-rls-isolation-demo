#backend/test_rls_status.py
from database import get_connection

conn = get_connection()
cur = conn.cursor()

cur.execute("""
SELECT
    relrowsecurity,
    relforcerowsecurity
FROM pg_class
WHERE relname='knowledge_nodes';
""")

print(cur.fetchall())

cur.close()
conn.close()

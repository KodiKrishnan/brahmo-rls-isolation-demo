# backend/test_claims.py
from database import get_connection

conn = get_connection()
cur = conn.cursor()

cur.execute(
    "SELECT set_config('app.current_org_id', %s, false)",
    ('supra',)
)

cur.execute("""
SELECT current_setting('app.current_org_id', true);
""")

print(cur.fetchone())

cur.close()
conn.close()

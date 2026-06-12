from database import get_connection

try:
    conn = get_connection()

    cur = conn.cursor()

    cur.execute("SELECT current_user;")

    user = cur.fetchone()[0]

    print(f"Connected successfully as: {user}")

    cur.close()
    conn.close()

except Exception as e:
    print(f"Connection failed: {e}")

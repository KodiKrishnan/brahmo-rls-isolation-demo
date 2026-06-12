from database import get_connection
from rls.jwt_simulator import apply_user_context

def run_query_as_user(user):

    conn = get_connection()

    try:

        cur = conn.cursor()

        apply_user_context(cur, user)

        cur.execute("""
            SELECT
                id,
                org_id,
                department,
                title
            FROM knowledge_nodes
            ORDER BY id
        """)

        columns = [desc[0] for desc in cur.description]

        rows = [
            dict(zip(columns, row))
            for row in cur.fetchall()
        ]

        return rows

    finally:

        cur.close()
        conn.close()
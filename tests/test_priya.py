from models.users import USERS
from rls.query_executor import run_query_as_user


rows = run_query_as_user(USERS["priya"])

print(f"Rows visible to Priya: {len(rows)}")

for row in rows:
    print(row)
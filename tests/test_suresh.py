# test_suresh.py

from models.users import USERS
from rls.query_executor import run_query_as_user

rows = run_query_as_user(USERS["suresh"])

print(f"Suresh sees: {len(rows)} rows")

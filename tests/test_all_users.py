# test_all_users.py

from models.users import USERS
from rls.query_executor import run_query_as_user

print("-" * 40)

for _, user in USERS.items():

    rows = run_query_as_user(user)

    print(
        f"{user.name:<15} -> {len(rows)} rows"
    )

print("-" * 40)

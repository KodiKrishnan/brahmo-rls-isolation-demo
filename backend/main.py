from fastapi import FastAPI
from models.users import USERS
from rls.query_executor import run_query_as_user
from fastapi.middleware.cors import CORSMiddleware


app = FastAPI(
    title="BRAHMO RLS Isolation Demo",
    version="1.0.0",
    description="PostgreSQL Row Level Security Demonstration"
)

@app.get("/health")
def health():
    return {
        "status": "healthy"
    }

@app.get("/")
def home():
    return {
        "message": "BRAHMO RLS Demo Running"
    }

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:3000"
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"]
)

@app.get("/users")
def get_users():

    return list(USERS.keys())


@app.get("/query/{username}")
def query_as_user(username: str):

    username = username.lower()

    user = USERS.get(username)

    if not user:
        return {
            "error": f"User '{username}' not found"
        }

    user = USERS[username]

    rows = run_query_as_user(user)

    return {
        "user": user.name,
        "count": len(rows),
        "rows": rows
    }


@app.get("/compare")
def compare_users():

    result = {}

    for username, user in USERS.items():

        rows = run_query_as_user(user)

        result[user.name] = len(rows)

    return result

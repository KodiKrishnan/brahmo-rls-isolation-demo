# BRAHMO RLS Isolation Demo

## Overview

The BRAHMO RLS Isolation Demo demonstrates secure multi-tenant data access using PostgreSQL Row-Level Security (RLS). The system simulates healthcare users with varying organizational affiliations, departments, hierarchy levels, and compliance clearances.

The objective is to prove that data security is enforced directly at the database layer rather than through application logic.

## Key Security Principles

### Organization Isolation

Users can only access records belonging to their organization.

### Department-Based Access

Users can access records from:

* Their own department
* Hospital-wide records
* Zone-2 shared records

### Hierarchy Enforcement

Access is controlled using hierarchy thresholds.

Examples:

* Nurse Priya (L10)
* Dr. Ananya (L8)
* Dr. Vikram (HOD)
* Admin Suresh (ADMIN)

### Compliance Controls

Records tagged with:

* MNPI
* CONFIDENTIAL

require corresponding user clearances.

## Architecture

Frontend:

* Next.js 16
* TypeScript

Backend:

* FastAPI
* Python 3.12

Database:

* PostgreSQL (Supabase)

Security:

* PostgreSQL Row-Level Security
* Session-based claim simulation
* Application role enforcement

## Demonstration Results

| User        | Visible Records |
| ----------- | --------------- |
| Priya       | 3               |
| Vikram      | 13              |
| Suresh      | 24              |
| Ananya      | 2               |
| City Doctor | 2               |

These results validate that PostgreSQL enforces security boundaries through RLS policies.

## Running the Application

### Backend

```bash
uvicorn main:app --reload
```

### Frontend

```bash
npm install
npm run dev
```

### Docker

```bash
docker compose up --build
```

Frontend:

http://localhost:3000

Backend:

http://localhost:8000/docs

## Security Notes

The application intentionally avoids application-layer filtering.

All access restrictions are enforced inside PostgreSQL through Row-Level Security policies, ensuring that unauthorized records are never returned to the application layer.

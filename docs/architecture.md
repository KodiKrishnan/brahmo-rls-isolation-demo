# Architecture and Security Design

## Objective

Demonstrate database-enforced multi-tenant isolation using PostgreSQL Row-Level Security.

## High-Level Architecture

User
↓
Next.js Frontend
↓
FastAPI Backend
↓
Application Role (brahmo_app)
↓
PostgreSQL RLS Policies
↓
Knowledge Nodes

## Why PostgreSQL RLS?

Traditional applications often filter records after retrieval.

Example:

Application
→ SELECT *
→ Filter in code

This approach risks:

* Data leakage
* Logic bugs
* Security bypasses

With RLS:

Application
→ SELECT *
→ PostgreSQL filters automatically

Unauthorized records never leave the database.

## Security Layers

### Layer 1 – Organization Isolation

Condition:

org_id = current_setting('app.current_org_id')

Prevents cross-organization access.

Example:

City Clinic users cannot see Supra Hospital records.

---

### Layer 2 – Department Scope

Condition:

department = current_department
OR department IS NULL
OR zone = 2

Provides departmental visibility while allowing hospital-wide communication.

---

### Layer 3 – Permission Ceiling

Condition:

hierarchy_level >= user_ceiling

Exceptions:

ADMIN
HOD

Provides role-based visibility.

---

### Layer 4 – Compliance Filtering

Condition:

compliance_tags <@ user_clearance

Controls access to:

* MNPI
* CONFIDENTIAL

records.

## Silent Exclusion

The database never returns unauthorized rows.

No exceptions are thrown.

No "access denied" messages appear.

Unauthorized records simply do not exist from the user's perspective.

This design minimizes information leakage.

# Why Row-Level Security (RLS) is Essential for BRAHMO

## Executive Summary

Row-Level Security (RLS) is a critical security mechanism that enforces data access controls at the database layer rather than in application code. This document explains why RLS is essential for the BRAHMO healthcare application, addressing multi-tenant isolation, compliance requirements, and security best practices.

---

## 1. Introduction

The BRAHMO application manages sensitive healthcare data across multiple organizations and user roles. Without proper security controls, unauthorized data access could lead to:
- **HIPAA violations** and regulatory penalties
- **Patient privacy breaches** affecting trust and reputation
- **Legal liability** for data misuse or exposure
- **Security vulnerabilities** in application logic

Row-Level Security solves these challenges by moving security enforcement from the application layer to the database layer, where it cannot be bypassed.

---

## 2. The Problem: Why Application-Level Filtering Isn't Sufficient

### Traditional Approach (Without RLS)

```
User Request
    ↓
Application Code
    ↓
SELECT * FROM knowledge_nodes  ← No filtering at database layer
    ↓
Application filters records in code
    ↓
Returns filtered data to user
```

### Risks of Application-Level Filtering

#### 2.1 Data Leakage
- **SQL Injection**: Attackers can bypass application filters
- **Memory Exposure**: Unauthorized data temporarily loaded into memory
- **Logging/Caching**: Sensitive data accidentally logged or cached
- **API Vulnerabilities**: Filtering logic in endpoints can be circumvented

#### 2.2 Logic Bugs
- Developers may forget to apply filters consistently across all queries
- Complex filtering logic across multiple tables increases error probability
- Maintenance challenges when security requirements change
- Different code paths may implement security differently

#### 2.3 Security Bypasses
- Junior developers may not understand security implications
- Refactoring code could accidentally remove security checks
- Multiple developers working independently may create inconsistencies
- Third-party libraries may not respect application-level filters

#### 2.4 Performance Overhead
- Retrieving all records just to filter in code is inefficient
- Transfers unnecessary data over the network
- Increases database load for large datasets
- Delays response times for users

### Real-World Example
```python
# VULNERABLE: Application-level filtering
@app.get("/knowledge_nodes")
def get_knowledge_nodes(user_id: str):
    nodes = db.query("SELECT * FROM knowledge_nodes")
    # What if filter is forgotten here?
    filtered = [n for n in nodes if n.org_id == user.org_id]
    return filtered

# PROBLEM: If filtering logic is missing or changed, 
# unauthorized data is exposed at the database level
```

---

## 3. The Solution: PostgreSQL Row-Level Security

### How RLS Works

```
User Request
    ↓
Application Code
    ↓
SELECT * FROM knowledge_nodes
    ↓
PostgreSQL RLS Policies (ENFORCED)
    ↓
Only authorized rows returned
    ↓
Returns filtered data to user
```

### Key Advantages

#### 3.1 Database-Level Enforcement
- Security policies are enforced **directly in the database engine**
- Cannot be bypassed by application code
- Applies to **all queries**, regardless of the application layer
- Even direct database connections are protected (if using application roles)

#### 3.2 Eliminates Logic Bugs
- Single source of truth for security policies
- Policies are defined in SQL, not scattered across code
- Consistent enforcement across all applications
- Easier to audit and review security rules

#### 3.3 Defense in Depth
- RLS complements application-level security
- Multiple layers prevent single points of failure
- Even if application logic fails, database still protects data
- Reduces risk of accidental vulnerabilities

#### 3.4 Compliance Ready
- Audit trails show exactly which rows each user accessed
- Demonstrates compliance with regulatory requirements (HIPAA, GDPR)
- RLS policies document security requirements
- Simplifies security reviews and certifications

---

## 4. BRAHMO's Multi-Tenant Security Requirements

### 4.1 Organization Isolation (Layer 1)

**Requirement**: Users must only access data from their organization

**Example**: 
- City Clinic users should NEVER see Supra Hospital records
- Supra Hospital users should NEVER see City Clinic records

**RLS Policy**:
```sql
org_id = current_setting('app.current_org_id')
```

**Why Without RLS This Fails**:
- A bug in application code could expose all organizations' data
- Attackers could modify the `org_id` parameter to access other organizations
- Large scale queries might accidentally skip the filter

### 4.2 Department-Based Access (Layer 2)

**Requirement**: Users can access:
- Records from their own department
- Hospital-wide records (shared across departments)
- Zone-2 specific records

**Example**:
- Dr. Vikram (Orthopedics HOD) can see Orthopedics + hospital-wide records
- Dr. Ananya (Medicine) can see Medicine + hospital-wide records

**RLS Policy**:
```sql
department = current_department
OR department IS NULL  -- Hospital-wide records
OR zone = 2            -- Shared zone records
```

**Why Without RLS This Fails**:
- Complex filtering logic prone to bugs
- Easy to accidentally grant too broad access
- Hard to maintain consistency across multiple queries

### 4.3 Hierarchy-Based Visibility (Layer 3)

**Requirement**: Users can only see records at or below their hierarchy level

**Example**:
- Nurse Priya (L10): Lowest access, sees only basic records
- Dr. Ananya (L8): Moderate access, sees more records
- Dr. Vikram (HOD/L4): High access, sees most records
- Admin Suresh (ADMIN/L1): Full access to all records

**RLS Policy**:
```sql
hierarchy_level >= user_ceiling
OR user_role = 'ADMIN'
OR user_role = 'HOD'
```

**Why Without RLS This Fails**:
- Each query needs to implement hierarchy logic
- Role-based logic scattered across codebase
- Promotions/demotions require updates everywhere
- Easy to miss edge cases (e.g., HOD exceptions)

### 4.4 Compliance-Based Access (Layer 4)

**Requirement**: Access to sensitive records (MNPI, CONFIDENTIAL) requires proper clearance

**Example**:
- Nurse Priya has NO clearances → Cannot see MNPI/CONFIDENTIAL records
- Admin Suresh has MNPI + CONFIDENTIAL clearances → Can see all records
- Dr. Vikram has NO clearances → Cannot see MNPI/CONFIDENTIAL records

**RLS Policy**:
```sql
compliance_tags IS NULL                           -- No tags = accessible
OR compliance_tags <@ user_clearance              -- User has required tags
OR user_role = 'ADMIN'                            -- Admins bypass this
```

**Why Without RLS This Fails**:
- Compliance violations could result in regulatory penalties
- Hard to guarantee compliance across all code paths
- Easy to accidentally expose regulated data
- Audit trails become difficult to maintain

---

## 5. Real-World Attack Scenarios Without RLS

### Scenario 1: SQL Injection
**Attacker Query**:
```sql
SELECT * FROM knowledge_nodes 
WHERE org_id = (SELECT MAX(org_id) FROM users)  -- Get any org's data
```

**Without RLS**: All records from any organization are exposed  
**With RLS**: PostgreSQL applies RLS policy, returns only authorized records

### Scenario 2: Privilege Escalation
**Attacker Action**: Modifies user session to claim higher privileges

**Without RLS**: Application code checks privileges, but if bypassed, all data is exposed  
**With RLS**: Database enforces hierarchy_level regardless of session claims

### Scenario 3: Accidental Code Bug
**Bug**: Developer forgets compliance check in one query
```python
# NEW FEATURE - forgot compliance check
@app.get("/export_nodes")
def export_knowledge_nodes():
    return db.query("SELECT * FROM knowledge_nodes")  # BUG: No filtering!
```

**Without RLS**: All data (including MNPI/CONFIDENTIAL) exported  
**With RLS**: Database still filters to authorized records only

### Scenario 4: Third-Party Integration
**Scenario**: Using an ORM or query builder that doesn't implement custom filtering

**Without RLS**: No security guarantee  
**With RLS**: Database enforces security regardless of query construction method

---

## 6. BRAHMO Security Architecture

### Multi-Layer Defense

```
┌─────────────────────────────────────────────────┐
│         Authentication (JWT Tokens)              │
│  Verifies: WHO is making the request             │
└──────────────┬──────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────┐
│    Application Authorization (Role Checks)      │
│  Verifies: Basic permission (can user access?)  │
└──────────────┬──────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────┐
│  PostgreSQL Row-Level Security (Policies)       │
│  Verifies: Exactly WHICH rows user can access   │
│  - Organization isolation                       │
│  - Department boundaries                        │
│  - Hierarchy levels                             │
│  - Compliance clearances                        │
└──────────────┬──────────────────────────────────┘
               │
               ▼
        Only authorized data returned
```

### Why All Layers Are Needed

| Layer | Purpose | Risk if Missing |
|-------|---------|-----------------|
| Authentication | Verify user identity | Impersonation attacks |
| Application Authorization | Basic permission checks | Role bypass |
| **RLS Policies** | **Fine-grained row access** | **Data leakage** |

---

## 7. Access Control Demonstration

### Real Example: Four Users, Same Table, Different Views

**Database Table** (knowledge_nodes): 24 total records

| User | Role | Organization | Department | Hierarchy | Visible Records |
|------|------|--------------|-----------|-----------|-----------------|
| Priya | VIEWER | Supra | Orthopedics | L10 | **3** |
| Ananya | EDITOR | Supra | Medicine | L8 | **2** |
| Vikram | HOD | Supra | Orthopedics | L4 | **13** |
| Suresh | ADMIN | Supra | Administration | L1 | **24** |

**Same `SELECT *` query, different results** — enforced by RLS policies

### How RLS Achieves This

```sql
-- Query runs: SELECT * FROM knowledge_nodes

-- PostgreSQL checks RLS policy for EACH row:
-- Row 1: Priya can see it? (org_id match + dept match + hierarchy OK + no compliance issues)
-- Row 2: Priya can see it? (org_id match + dept match + hierarchy OK + compliance required but Priya has no clearance)
-- Row 3: Priya can see it? (org_id match + dept match + hierarchy OK + no compliance issues)
-- ...and so on for all 24 rows

-- Result: Only 3 rows returned to Priya
```

---

## 8. Compliance and Regulatory Benefits

### HIPAA (Healthcare)
- **RLS enforces access controls** required by HIPAA Security Rule
- **Audit trails** show exactly who accessed what
- **Role-based policies** demonstrate compliance with minimum access principles

### GDPR (Data Protection)
- **Data minimization**: Users only see necessary data
- **Access controls**: Enforced at database layer
- **Audit capabilities**: Track data access for data subject requests

### SOC 2
- **Access control**: Database-level security
- **Monitoring**: Can audit all data access
- **Configuration management**: RLS policies are documented security controls

---

## 9. Operational Benefits

### 9.1 Simplified Application Code
```python
# WITHOUT RLS: Complex filtering logic
@app.get("/nodes")
def get_nodes(user_id: str):
    user = get_user(user_id)
    nodes = db.query("SELECT * FROM knowledge_nodes")
    
    # Filter by organization
    nodes = [n for n in nodes if n.org_id == user.org_id]
    
    # Filter by department
    nodes = [n for n in nodes 
             if n.department == user.department 
             or n.department is None 
             or n.zone == 2]
    
    # Filter by hierarchy
    nodes = [n for n in nodes 
             if n.hierarchy_level >= user.hierarchy_ceiling 
             or user.role in ['ADMIN', 'HOD']]
    
    # Filter by compliance
    nodes = [n for n in nodes 
             if n.compliance_tags is None 
             or set(n.compliance_tags) & set(user.clearances)]
    
    return nodes

# WITH RLS: Simple query
@app.get("/nodes")
def get_nodes():
    return db.query("SELECT * FROM knowledge_nodes")
    # RLS handles all filtering automatically!
```

### 9.2 Easy Maintenance
- Change security rules in one place (RLS policies)
- All queries automatically get updated behavior
- Less code means fewer bugs
- Easier to review security changes

### 9.3 Scalability
- Efficient: RLS filters at database layer before returning data
- No memory overhead from filtering in application
- Better performance on large datasets
- Direct benefit as data grows

### 9.4 Multi-Application Support
- Multiple applications accessing same database
- All applications get same security guarantees
- No need to implement security in each application
- Ensures consistency across tech stack

---

## 10. Security Testing and Validation

### BRAHMO Test Suite
The application includes comprehensive tests validating RLS enforcement:

```python
# Test 1: Verify Priya sees exactly 3 records
test_priya.py  ✓

# Test 2: Verify Ananya sees exactly 2 records
test_ananya.py  ✓

# Test 3: Verify Vikram sees exactly 13 records
test_vikram.py  ✓

# Test 4: Verify Suresh sees exactly 24 records
test_suresh.py  ✓

# Test 5: Verify RLS policies are active
test_rls_status.py  ✓

# Test 6: Verify claim injection works correctly
test_claims.py  ✓

# Test 7: Verify database connection setup
test_connection.py  ✓
```

---

## 11. Comparison: With RLS vs. Without RLS

| Aspect | Without RLS | With RLS |
|--------|------------|----------|
| **Security Enforcement** | Application code | Database layer |
| **Bypass Risk** | High (logic bugs, SQL injection) | Minimal (database enforced) |
| **Code Complexity** | High (filtering everywhere) | Low (simple queries) |
| **Maintenance** | Difficult (changes needed in many places) | Easy (centralized policies) |
| **Consistency** | Error-prone (different developers, different implementations) | Guaranteed (one source of truth) |
| **Performance** | Wasteful (filters after retrieval) | Efficient (filters before retrieval) |
| **Compliance** | Hard to prove and audit | Easy to demonstrate and audit |
| **Multi-app Support** | Each app implements own security | Shared security layer |
| **Developer Training** | High (security knowledge required everywhere) | Lower (concentrated in policies) |

---

## 12. Implementation in BRAHMO

### RLS Policy Structure
```sql
-- Organization Isolation (Layer 1)
CREATE POLICY "org_isolation" ON knowledge_nodes
  USING (org_id = current_setting('app.current_org_id'));

-- Department Access (Layer 2)
CREATE POLICY "department_access" ON knowledge_nodes
  USING (
    department = current_setting('app.current_department')
    OR department IS NULL
    OR zone = 2
  );

-- Hierarchy Control (Layer 3)
CREATE POLICY "hierarchy_level" ON knowledge_nodes
  USING (
    hierarchy_level >= 
      (current_setting('app.user_ceiling')::int)
    OR current_setting('app.user_role') IN ('ADMIN', 'HOD')
  );

-- Compliance Filtering (Layer 4)
CREATE POLICY "compliance_tags" ON knowledge_nodes
  USING (
    compliance_tags IS NULL
    OR compliance_tags <@ 
      current_setting('app.user_clearance')::text[]
    OR current_setting('app.user_role') = 'ADMIN'
  );
```

### Session Setup
```python
# Set claims in PostgreSQL session
def set_rls_context(user_id, org_id, department, hierarchy_ceiling, role, clearances):
    db.execute(f"SELECT set_config('app.current_user_id', '{user_id}', false)")
    db.execute(f"SELECT set_config('app.current_org_id', '{org_id}', false)")
    db.execute(f"SELECT set_config('app.current_department', '{department}', false)")
    db.execute(f"SELECT set_config('app.user_ceiling', '{hierarchy_ceiling}', false)")
    db.execute(f"SELECT set_config('app.user_role', '{role}', false)")
    db.execute(f"SELECT set_config('app.user_clearance', '{clearances}', false)")
```

---

## 13. Conclusion

Row-Level Security is **not optional** for BRAHMO because:

1. **Healthcare Data is Sensitive**: Patient information requires strict access controls
2. **Multi-Tenant Architecture**: Multiple organizations sharing infrastructure need rock-solid isolation
3. **Regulatory Requirements**: HIPAA, GDPR, and other regulations expect database-level controls
4. **Security Best Practices**: Defense in depth requires multiple security layers
5. **Operational Excellence**: Centralized security policies reduce bugs and maintenance costs
6. **Audit and Compliance**: RLS provides clear audit trails for regulatory reviews
7. **Future-Proofing**: As BRAHMO grows, RLS scales better than application-level filtering

### RLS is Not...
- ❌ Optional extra layer
- ❌ Replacement for authentication
- ❌ Excuse for weak application security
- ❌ Substitute for encryption

### RLS is...
- ✅ Essential security mechanism
- ✅ Complement to application security
- ✅ Database-enforced access control
- ✅ Industry best practice for multi-tenant systems
- ✅ Regulatory requirement for healthcare applications

---

## 14. References

- PostgreSQL Row-Level Security: https://www.postgresql.org/docs/current/ddl-rowsecurity.html
- HIPAA Security Rule: https://www.hhs.gov/hipaa/for-professionals/security/index.html
- GDPR Access Control: https://gdpr-info.eu/articles/lawfulness-processing/
- SOC 2 Security: https://www.aicpa.org/resources/landing/trust-services
- Multi-Tenant Security Patterns: https://learn.microsoft.com/en-us/azure/architecture/guide/multitenant/

---

**Document Version**: 1.0  
**Date**: June 2026  
**Project**: BRAHMO RLS Isolation Demo  
**Classification**: Confidential

-- ============================================================
-- Row Level Security Configuration
-- BRAHMO Assessment
-- ============================================================

ALTER TABLE knowledge_nodes ENABLE ROW LEVEL SECURITY;

ALTER TABLE knowledge_nodes FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS knowledge_access_policy
ON knowledge_nodes;

CREATE POLICY knowledge_access_policy
ON knowledge_nodes
FOR SELECT
USING (

```
-- Boundary 1: Organization Isolation
org_id = current_setting('app.current_org_id', true)

AND

-- Boundary 2: Department Scope
(
    department = current_setting('app.current_department', true)
    OR department IS NULL
    OR zone = 2
    OR current_setting('app.current_role', true) = 'ADMIN'
)

AND

-- Boundary 3: Hierarchy Ceiling
(
    hierarchy_level >=
    current_setting('app.current_ceiling', true)::integer

    OR current_setting('app.current_role', true)
       IN ('ADMIN', 'HOD')
)

AND

-- Boundary 4: Compliance Filter
(
    compliance_tags = '{}'::text[]
    OR compliance_tags IS NULL
    OR compliance_tags <@
       string_to_array(
           current_setting(
               'app.current_clearance',
               true
           ),
           ','
       )
)
```

);

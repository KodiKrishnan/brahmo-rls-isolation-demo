-- SIMULATE DIFFERENT USERS via set_config
-- Run each block, then run SELECT * FROM knowledge_nodes
-- ============================================================

-- Nurse Priya (VIEWER, L10, Ortho, no clearance)
SELECT set_config('app.current_org_id', 'supra', true);
SELECT set_config('app.current_role', 'VIEWER', true);
SELECT set_config('app.current_department', 'ortho', true);
SELECT set_config('app.current_ceiling', '10', true);
SELECT set_config('app.current_clearance', '', true);
SELECT COUNT(*), array_agg(id ORDER BY id) FROM knowledge_nodes;
-- Expected: ~10-12 nodes (Ortho L10+, Zone2 L10+, no MNPI)

-- Dr. Vikram (HOD, L4, Ortho, no clearance)
SELECT set_config('app.current_org_id', 'supra', true);
SELECT set_config('app.current_role', 'HOD', true);
SELECT set_config('app.current_department', 'ortho', true);
SELECT set_config('app.current_ceiling', '4', true);
SELECT set_config('app.current_clearance', '', true);
SELECT COUNT(*), array_agg(id ORDER BY id) FROM knowledge_nodes;
-- Expected: ~14-16 nodes (all Ortho + Zone2 + hospital-wide, all levels, no MNPI)

-- Admin Suresh (ADMIN, L1, admin, MNPI+CONFIDENTIAL clearance)
SELECT set_config('app.current_org_id', 'supra', true);
SELECT set_config('app.current_role', 'ADMIN', true);
SELECT set_config('app.current_department', 'admin', true);
SELECT set_config('app.current_ceiling', '1', true);
SELECT set_config('app.current_clearance', 'MNPI,CONFIDENTIAL', true);
SELECT COUNT(*), array_agg(id ORDER BY id) FROM knowledge_nodes;
-- Expected: 25 nodes (ALL Supra nodes — all depts, all levels, all compliance)

-- Dr. Ananya (EDITOR, L8, Medicine, no clearance)
SELECT set_config('app.current_org_id', 'supra', true);
SELECT set_config('app.current_role', 'EDITOR', true);
SELECT set_config('app.current_department', 'medicine', true);
SELECT set_config('app.current_ceiling', '8', true);
SELECT set_config('app.current_clearance', '', true);
SELECT COUNT(*), array_agg(id ORDER BY id) FROM knowledge_nodes;
-- Expected: ~9-11 nodes (Medicine L8+, Zone2 L8+, hospital-wide L8+, no MNPI)

-- City Clinic Doctor (EDITOR, L8, Medicine)
SELECT set_config('app.current_org_id', 'city_clinic', true);
SELECT set_config('app.current_role', 'EDITOR', true);
SELECT set_config('app.current_department', 'medicine', true);
SELECT set_config('app.current_ceiling', '8', true);
SELECT set_config('app.current_clearance', '', true);
SELECT COUNT(*), array_agg(id ORDER BY id) FROM knowledge_nodes;
-- Expected: 3-5 nodes (ONLY City Clinic nodes — ZERO Supra nodes)

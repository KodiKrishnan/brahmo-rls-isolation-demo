-- ============================================================
-- SUPRA HOSPITAL (25 nodes)
-- ============================================================

INSERT INTO knowledge_nodes (id, org_id, type, title, content, hierarchy_level, department, zone, compliance_tags) VALUES

-- ZONE 2 GLOBALS (visible to all Supra users within dept/ceiling/compliance)
('S-G01', 'supra', 'CONSTRAINT', 'Warfarin-NSAID Never Combine',
 'CRITICAL: Never prescribe NSAIDs to patients on Warfarin. GI bleed risk.',
 3, NULL, 2, '{}'),
('S-G02', 'supra', 'CONSTRAINT', 'Two-Person Transfusion Verification',
 'All blood transfusions require two-person verification.',
 3, NULL, 2, '{}'),
('S-G03', 'supra', 'CONSTRAINT', 'Hand Hygiene 5-Moment',
 'WHO 5-moment hand hygiene. Supra target 95%.',
 3, NULL, 2, '{}'),
('S-G04', 'supra', 'FACT', 'Emergency Codes',
 'Blue=arrest, Red=fire, Pink=abduction, Grey=combative.',
 3, NULL, 2, '{}'),

-- ZONE 2 GLOBAL WITH MNPI TAG (invisible to non-cleared users)
('S-G05', 'supra', 'DECISION', 'Hospital Expansion Plan Confidential',
 'Board-approved: 80 beds by Q4 2027. ₹85 Cr investment.',
 1, NULL, 2, '{"MNPI","CONFIDENTIAL"}'),

-- ZONE 2 GLOBAL AT HOD LEVEL (invisible to L10 VIEWER)
('S-G06', 'supra', 'DECISION', 'Department Budget Allocation Formula',
 'Budget formula: 45% implants, 30% staff, 15% equipment, 10% training.',
 4, NULL, 2, '{}'),

-- ORTHOPAEDICS (department = 'ortho')
('S-O01', 'supra', 'DECISION', 'Paracetamol First-Line Post-TKR',
 'Paracetamol 650mg QDS. Escalate: Tramadol if VAS > 6.',
 8, 'ortho', 1, '{}'),
('S-O02', 'supra', 'CONSTRAINT', 'DVT Prophylaxis All Surgical',
 'Enoxaparin 40mg SC daily. TKR 14d, THR 28d.',
 5, 'ortho', 1, '{}'),
('S-O03', 'supra', 'ANTI_PATTERN', 'Never Discharge TKR Under 48h',
 'Past DVT incident after 36-hour discharge.',
 5, 'ortho', 1, '{}'),
('S-O04', 'supra', 'FACT', 'Ortho Ward 45 Beds',
 'Ortho Ward: 45 beds. Overflow to Medicine in winter.',
 10, 'ortho', 1, '{}'),
('S-O05', 'supra', 'FACT', 'Ortho Nurse Ratio 1:6',
 'Day 1:6, night 1:8, post-op 1:4.',
 10, 'ortho', 1, '{}'),
('S-O06', 'supra', 'DECISION', 'Zimmer Biomet Implant Preference',
 'Zimmer preferred. S&N for revisions only.',
 5, 'ortho', 1, '{}'),

-- ORTHO HOD-LEVEL (Level 4 — invisible to Priya L10)
('S-O07', 'supra', 'DECISION', 'Ortho Budget 2026 ₹4.2Cr',
 'FY 2026: implants 45%, staffing 30%, new arthroscopy Q3.',
 4, 'ortho', 1, '{"MNPI"}'),
('S-O08', 'supra', 'DECISION', 'Vendor Negotiation Zimmer',
 'Renegotiate July 2026. Target 12% discount on 200+ volume.',
 4, 'ortho', 1, '{"MNPI","CONFIDENTIAL"}'),

-- GENERAL MEDICINE (department = 'medicine')
('S-M01', 'supra', 'DECISION', 'Sepsis Protocol v3 2026',
 'Lactate within 1 HOUR. Pip-Tazo empiric.',
 5, 'medicine', 1, '{}'),
('S-M02', 'supra', 'CONSTRAINT', 'Diabetic Fasting Protocol',
 'Adjust insulin timing not dose. Skip Glimepiride on fast days.',
 5, 'medicine', 1, '{}'),
('S-M03', 'supra', 'ANTI_PATTERN', 'Sliding Scale Alone Bad',
 'Never sliding scale alone. Always basal insulin.',
 8, 'medicine', 1, '{}'),
('S-M04', 'supra', 'FACT', 'Medicine Specialty Clinics',
 'DM Mon/Wed, HTN Tue/Thu, Respiratory Fri.',
 10, 'medicine', 1, '{}'),

-- CARDIOLOGY (department = 'cardiology')
('S-C01', 'supra', 'CONSTRAINT', 'Cardiac Cath Consent 4 Hours',
 'Written consent minimum 4 hours before catheterization.',
 5, 'cardiology', 1, '{}'),
('S-C02', 'supra', 'DECISION', 'CCU Troponin Serial Protocol',
 'hs-cTnI at 0, 3, 6 hours. Early rule-out at 1h if <5.',
 8, 'cardiology', 1, '{}'),
('S-C03', 'supra', 'FACT', 'ATOM-2026 Trial Confidential',
 'Atorvastatin optimization trial. 50 patients. PI: Dr. Mehta.',
 5, 'cardiology', 1, '{"MNPI","CONFIDENTIAL"}'),

-- HOSPITAL-WIDE ADMIN (Level 1 — visible only to ADMIN)
('S-A01', 'supra', 'DECISION', 'Staff Salary Restructuring',
 'Nurses +12%, technicians +8%. Effective July 2026.',
 1, NULL, 1, '{"MNPI","CONFIDENTIAL"}'),
('S-A02', 'supra', 'FACT', 'NABH Accreditation Status',
 'Valid until March 2027. Gap: medication error reporting 82%.',
 3, NULL, 1, '{}'),

-- PATIENT-LEVEL (Level 12 — accessible by ward staff)
('S-P01', 'supra', 'CONSTRAINT', 'Patient Rajan: No NSAIDs',
 'Absolute contraindication. Cardiac stent + Warfarin.',
 12, 'ortho', 1, '{}'),

-- ============================================================
-- CITY CLINIC (5 nodes — completely separate org)
-- ============================================================

('CC-01', 'city_clinic', 'CONSTRAINT', 'Hand Hygiene Policy',
 'Alcohol-based handrub mandatory before patient contact.',
 3, NULL, 2, '{}'),
('CC-02', 'city_clinic', 'DECISION', 'Paracetamol Dosing',
 'Adults: 500mg QDS max. Children: weight-based.',
 5, 'medicine', 1, '{}'),
('CC-03', 'city_clinic', 'FACT', 'Clinic Hours',
 'Mon-Sat 8am-8pm. Sunday emergency only.',
 10, NULL, 1, '{}'),
('CC-04', 'city_clinic', 'DECISION', 'Referral Policy',
 'Refer to district hospital for any surgical case.',
 5, 'medicine', 1, '{}'),
('CC-05', 'city_clinic', 'FACT', 'Staff Count',
 '2 doctors, 4 nurses, 1 pharmacist, 1 lab tech.',
 10, NULL, 1, '{}');

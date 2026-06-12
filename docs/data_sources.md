# Data Model and Test Dataset

## Organizations

### Supra Hospital

Large tertiary-care hospital containing:

* Cardiology
* Medicine
* Orthopedics
* Administration

### City Clinic

Independent clinic with limited operational data.

---

## Knowledge Node Structure

| Column          | Purpose                 |
| --------------- | ----------------------- |
| id              | Unique identifier       |
| org_id          | Organization ownership  |
| department      | Department ownership    |
| hierarchy_level | Visibility threshold    |
| compliance_tags | Regulatory restrictions |
| zone            | Sharing boundary        |
| title           | Node title              |
| content         | Node content            |

---

## Simulated Users

### Priya

Role: VIEWER

Department: Orthopedics

Hierarchy Ceiling: 10

Clearance: None

Expected Records: 3

---

### Vikram

Role: HOD

Department: Orthopedics

Hierarchy Ceiling: 4

Clearance: None

Expected Records: 13

---

### Suresh

Role: ADMIN

Department: Administration

Hierarchy Ceiling: 1

Clearance:

* MNPI
* CONFIDENTIAL

Expected Records: 24

---

### Ananya

Role: EDITOR

Department: Medicine

Hierarchy Ceiling: 8

Clearance: None

Expected Records: 2

---

### City Doctor

Role: EDITOR

Organization: City Clinic

Expected Records: 2

---

## Validation Results

| User        | Expected | Actual |
| ----------- | -------- | ------ |
| Priya       | 3        | 3      |
| Vikram      | 13       | 13     |
| Suresh      | 24       | 24     |
| Ananya      | 2        | 2      |
| City Doctor | 2        | 2      |

All test cases passed successfully.

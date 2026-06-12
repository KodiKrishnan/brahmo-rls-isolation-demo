from models.user_profile import UserProfile


USERS = {
    "priya": UserProfile(
        name="Priya",
        org_id="supra",
        role="VIEWER",
        department="ortho",
        ceiling=10,
        clearance=""
    ),

    "vikram": UserProfile(
        name="Vikram",
        org_id="supra",
        role="HOD",
        department="ortho",
        ceiling=4,
        clearance=""
    ),

    "suresh": UserProfile(
        name="Suresh",
        org_id="supra",
        role="ADMIN",
        department="admin",
        ceiling=1,
        clearance="MNPI,CONFIDENTIAL"
    ),

    "ananya": UserProfile(
        name="Ananya",
        org_id="supra",
        role="EDITOR",
        department="medicine",
        ceiling=8,
        clearance=""
    ),

    "citydoctor": UserProfile(
        name="City Doctor",
        org_id="city_clinic",
        role="EDITOR",
        department="medicine",
        ceiling=8,
        clearance=""
    )
}
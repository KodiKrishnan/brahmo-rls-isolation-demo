from pydantic import BaseModel


class UserProfile(BaseModel):
    name: str
    org_id: str
    role: str
    department: str
    ceiling: int
    clearance: str
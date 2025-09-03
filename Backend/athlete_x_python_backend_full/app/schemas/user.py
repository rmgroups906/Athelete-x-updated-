import uuid
from pydantic import BaseModel, EmailStr
from app.models.user import UserRole
from typing import Optional

class UserBase(BaseModel):
    email: EmailStr
    name: Optional[str] = None   # ✅ Fixed

class UserCreate(UserBase):
    password: str

class User(UserBase):
    id: uuid.UUID
    role: Optional[str] = None

    class Config:
        from_attributes = True  # For Pydantic V2 (orm_mode in V1)

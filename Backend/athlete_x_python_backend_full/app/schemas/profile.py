import uuid
import uuid
from pydantic import BaseModel
from datetime import date
from app.models.profile import FitnessLevel
class ProfileBase(BaseModel):
    gender: str | None = None
    birthdate: date | None = None
    height_cm: float | None = None
    weight_kg: float | None = None
    fitness_level: FitnessLevel = FitnessLevel.beginner

class ProfileCreate(ProfileBase):
    pass

class Profile(ProfileBase):
    id: uuid.UUID
    user_id: uuid.UUID
    class Config:
        from_attributes = True
class HealthBase(BaseModel):
    bmi: float | None = None
    body_fat: float | None = None
    stress: float | None = None
    sleep_hours: float | None = None

class HealthCreate(HealthBase):
    pass

class Health(HealthBase):
    id: uuid.UUID
    user_id: uuid.UUID
    class Config:
        from_attributes = True

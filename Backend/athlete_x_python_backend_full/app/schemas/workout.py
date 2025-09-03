import uuid
import uuid
from pydantic import BaseModel, Json
from datetime import datetime

class WorkoutBase(BaseModel):
    program: str
    exercise: str
    duration_seconds: int
    calories: int | None = None
    perfect_reps: int | None = None
    raw_data_url: str | None = None
    perxpility_result: dict | None = None

class WorkoutCreate(WorkoutBase):
    pass

class Workout(WorkoutBase):
    id: uuid.UUID
    user_id: uuid.UUID
    start_ts: datetime
    class Config:
        from_attributes = True

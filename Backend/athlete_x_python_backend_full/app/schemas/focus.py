import uuid
import uuid
from pydantic import BaseModel
from app.models.focus import FocusLevel

class FocusBase(BaseModel):
    level: FocusLevel

class FocusUpdate(FocusBase):
    pass

class Focus(FocusBase):
    id: uuid.UUID
    user_id: uuid.UUID
    thresholds: dict
    class Config:
        from_attributes = True

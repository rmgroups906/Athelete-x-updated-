import uuid
import uuid
from pydantic import BaseModel
from datetime import datetime

class Notification(BaseModel):
    id: uuid.UUID
    message: str
    is_read: bool
    created_at: datetime
    class Config:
        from_attributes = True

class DeviceCreate(BaseModel):
    token: str

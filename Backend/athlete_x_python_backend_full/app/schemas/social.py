import uuid
import uuid
from pydantic import BaseModel
from datetime import datetime
from .user import User  # Import User schema for nesting
from app.models.social import SquadPrivacy

# --- Challenge Schemas ---
class ChallengeBase(BaseModel):
    title: str
    description: str | None = None
    end_ts: datetime

class ChallengeCreate(ChallengeBase):
    pass

class Challenge(ChallengeBase):
    id: uuid.UUID
    start_ts: datetime
    class Config:
        from_attributes = True

class LeaderboardEntry(BaseModel):
    user: User
    score: int
    class Config:
        from_attributes = True

# --- Squad Schemas ---
class SquadBase(BaseModel):
    name: str
    privacy: SquadPrivacy = SquadPrivacy.open

class SquadCreate(SquadBase):
    pass

class Squad(SquadBase):
    id: uuid.UUID
    owner_user_id: uuid.UUID
    class Config:
        from_attributes = True

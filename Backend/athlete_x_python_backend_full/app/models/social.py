import uuid
import uuid
import enum
from sqlalchemy import Column, String, Enum as SQLAlchemyEnum, ForeignKey, JSON, DateTime, Integer
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base
from datetime import datetime

# --- Challenges ---
class Challenge(Base):
    __tablename__ = "challenges"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    title = Column(String, nullable=False)
    description = Column(String)
    start_ts = Column(DateTime, default=datetime.utcnow)
    end_ts = Column(DateTime)
    rules = Column(JSON) # e.g., {"exercise": "squats", "min_reps": 100}
    participants = relationship("ChallengeParticipant", back_populates="challenge")

class ChallengeParticipant(Base):
    __tablename__ = "challenge_participants"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    challenge_id = Column(UUID(as_uuid=True), ForeignKey("challenges.id"), nullable=False)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False)
    joined_at = Column(DateTime, default=datetime.utcnow)
    score = Column(Integer, default=0)
    challenge = relationship("Challenge", back_populates="participants")
    user = relationship("User")

# --- Squads ---
class SquadPrivacy(str, enum.Enum):
    open = "open"
    private = "private"

class Squad(Base):
    __tablename__ = "squads"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name = Column(String, nullable=False, unique=True)
    owner_user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False)
    privacy = Column(SQLAlchemyEnum(SquadPrivacy), default=SquadPrivacy.open)
    owner = relationship("User")
    members = relationship("SquadMember", back_populates="squad")

class SquadMemberRole(str, enum.Enum):
    member = "member"
    admin = "admin"

class SquadMember(Base):
    __tablename__ = "squad_members"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    squad_id = Column(UUID(as_uuid=True), ForeignKey("squads.id"), nullable=False)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False)
    role = Column(SQLAlchemyEnum(SquadMemberRole), default=SquadMemberRole.member)
    joined_at = Column(DateTime, default=datetime.utcnow)
    squad = relationship("Squad", back_populates="members")
    user = relationship("User")

    

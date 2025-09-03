import uuid
import uuid
from sqlalchemy import Column, String, Integer, Float, ForeignKey, JSON, DateTime
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base
from datetime import datetime

class Workout(Base):
    __tablename__ = "workouts"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False)
    program = Column(String, index=True)
    exercise = Column(String, index=True)
    start_ts = Column(DateTime, default=datetime.utcnow)
    end_ts = Column(DateTime)
    duration_seconds = Column(Integer)
    calories = Column(Integer)
    perfect_reps = Column(Integer)
    raw_data_url = Column(String)
    perxpility_result = Column(JSON)
    user = relationship("User")

import uuid
import uuid
import enum
from sqlalchemy import Column, String, Enum as SQLAlchemyEnum, Date, Float, ForeignKey, JSON, DateTime
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base
from datetime import datetime

class FitnessLevel(str, enum.Enum):
    beginner = "beginner"
    intermediate = "intermediate"
    advanced = "advanced"

class Profile(Base):
    __tablename__ = "profiles"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), unique=True, nullable=False)
    gender = Column(String)
    birthdate = Column(Date)
    height_cm = Column(Float)
    weight_kg = Column(Float)
    fitness_level = Column(SQLAlchemyEnum(FitnessLevel), default=FitnessLevel.beginner)
    injuries = Column(JSON)
    user = relationship("User")

class Health(Base):
    __tablename__ = "health"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False)
    bmi = Column(Float)
    body_fat = Column(Float)
    stress = Column(Float)
    sleep_hours = Column(Float)
    measured_at = Column(DateTime, default=datetime.utcnow)
    user = relationship("User")

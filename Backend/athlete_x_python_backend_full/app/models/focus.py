import uuid
import uuid
import enum
from sqlalchemy import Column, Enum as SQLAlchemyEnum, ForeignKey, JSON
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base

class FocusLevel(str, enum.Enum):
    beginner = "beginner"
    intermediate = "intermediate"
    athlete = "athlete"

class Focus(Base):
    __tablename__ = "focus"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), unique=True, nullable=False)
    level = Column(SQLAlchemyEnum(FocusLevel), nullable=False, default=FocusLevel.beginner)
    thresholds = Column(JSON, nullable=False)
    user = relationship("User")

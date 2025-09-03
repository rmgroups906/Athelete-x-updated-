import uuid
import uuid
from sqlalchemy import Column, ForeignKey, JSON, DateTime
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base
from datetime import datetime

class LeaderboardSnapshot(Base):
    __tablename__ = "leaderboard_snapshots"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    challenge_id = Column(UUID(as_uuid=True), ForeignKey("challenges.id"), nullable=False)
    snapshot_ts = Column(DateTime, default=datetime.utcnow)
    data = Column(JSON, nullable=False)
    challenge = relationship("Challenge")

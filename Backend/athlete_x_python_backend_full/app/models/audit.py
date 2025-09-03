import uuid
from sqlalchemy import Column, String, ForeignKey, DateTime
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base
from datetime import datetime

class AuditLog(Base):
    __tablename__ = "audit_logs"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=True) 
    action = Column(String, nullable=False, index=True)
    meta_data = Column("metadata", String)  # ✅ Python name = meta_data, DB column = metadata
    created_at = Column(DateTime, default=datetime.utcnow)
    user = relationship("User")

import uuid
import uuid
import enum
from sqlalchemy import Column, String, ForeignKey, Integer, DateTime, Enum as SQLAlchemyEnum
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base
from datetime import datetime

class PaymentStatus(str, enum.Enum):
    succeeded = "succeeded"
    pending = "pending"
    failed = "failed"

class Payment(Base):
    __tablename__ = "payments"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False)
    stripe_charge_id = Column(String, unique=True, index=True)
    amount_cents = Column(Integer, nullable=False)
    currency = Column(String(3), nullable=False)
    status = Column(SQLAlchemyEnum(PaymentStatus), nullable=False, default=PaymentStatus.pending)
    product = Column(String)
    created_at = Column(DateTime, default=datetime.utcnow)
    user = relationship("User")

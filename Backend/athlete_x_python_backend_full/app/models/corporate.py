import uuid
import uuid
from sqlalchemy import Column, String, ForeignKey, JSON
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base

class CorporateAccount(Base):
    __tablename__ = "corporate_accounts"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name = Column(String, nullable=False, unique=True)
    billing_contact = Column(JSON)
    members = relationship("User", back_populates="corporate_account")

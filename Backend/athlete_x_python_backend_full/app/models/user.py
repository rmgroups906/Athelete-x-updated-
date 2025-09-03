import uuid
from sqlalchemy import Column, String, Enum as SQLAlchemyEnum, ForeignKey
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
import uuid
from app.core.database import Base
import enum


class UserRole(str, enum.Enum):
    user = "user"
    trainer = "trainer"
    admin = "admin"
    corporate = "corporate"


class User(Base):
    __tablename__ = "users"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    email = Column(String, unique=True, index=True, nullable=False)
    password_hash = Column(String, nullable=False)
    name = Column(String, nullable=True)
    role = Column(SQLAlchemyEnum(UserRole), nullable=False, default=UserRole.user)

    corporate_account_id = Column(UUID(as_uuid=True), ForeignKey("corporate_accounts.id"), nullable=True)
    corporate_account = relationship("CorporateAccount", back_populates="members")

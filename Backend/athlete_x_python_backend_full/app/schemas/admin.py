import uuid
import uuid
from pydantic import BaseModel
from .user import User

class AdminMetrics(BaseModel):
    total_users: int
    total_workouts: int
    total_squads: int

class AdminUserView(User):
    # You can add more admin-specific fields here if needed
    corporate_account_id: uuid.UUID | None = None

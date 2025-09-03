import uuid
# app/routers/admin.py
from fastapi import APIRouter, Depends, Query ,status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.security import get_current_admin_user
from app.models.user import User as UserModel
from app.models.workout import Workout as WorkoutModel
from app.models.social import Squad as SquadModel
from app.schemas import admin as admin_schema

router = APIRouter(prefix="/admin", tags=["Admin"], dependencies=[Depends(get_current_admin_user)])

@router.get("/users", response_model=list[admin_schema.AdminUserView])
def get_all_users(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    users = db.query(UserModel).offset(skip).limit(limit).all()
    return users

@router.get("/metrics", response_model=admin_schema.AdminMetrics)
def get_platform_metrics(db: Session = Depends(get_db)):
    total_users = db.query(UserModel).count()
    total_workouts = db.query(WorkoutModel).count()
    total_squads = db.query(SquadModel).count()
    return {
        "total_users": total_users,
        "total_workouts": total_workouts,
        "total_squads": total_squads
    }






from app.services import notification_service

# ... (existing endpoints)

@router.post("/users/{user_id}/notify", status_code=status.HTTP_202_ACCEPTED)
def send_notification_to_user(
    user_id: uuid.UUID,
    message: str,
    db: Session = Depends(get_db)
):
    notification_service.create_notification(db=db, user_id=user_id, message=message)
    return {"message": f"Notification queued for user {user_id}"}

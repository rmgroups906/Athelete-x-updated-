from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from app.core import security
from app.core.database import get_db
from app.models.user import User as UserModel
from app.models.workout import Workout as WorkoutModel
from app.schemas import workout as workout_schema

router = APIRouter(prefix="/workouts", tags=["Workouts"])


@router.post("/", response_model=workout_schema.Workout, status_code=status.HTTP_201_CREATED)
def save_workout(
    workout_data: workout_schema.WorkoutCreate,
    current_user: dict = Depends(security.get_current_user),
    db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")

    workout = WorkoutModel(
        **workout_data.model_dump(),
        user_id=user.id,
        end_ts=None  # ongoing workout
    )
    db.add(workout)
    db.commit()
    db.refresh(workout)

    return workout


@router.get("/", response_model=List[workout_schema.Workout])
def get_user_workouts(
    current_user: dict = Depends(security.get_current_user),
    db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")

    workouts = db.query(WorkoutModel).filter(WorkoutModel.user_id == user.id).all()
    return workouts


@router.patch("/{workout_id}/end", response_model=workout_schema.Workout)
def end_workout(
    workout_id: int,
    current_user: dict = Depends(security.get_current_user),
    db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")

    workout = db.query(WorkoutModel).filter(
        WorkoutModel.id == workout_id,
        WorkoutModel.user_id == user.id
    ).first()

    if not workout:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Workout not found")

    if workout.end_ts is not None:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Workout already ended")

    # ✅ set end timestamp
    workout.end_ts = datetime.utcnow()
    db.commit()
    db.refresh(workout)

    return workout

import uuid
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.core import security
from app.core.database import get_db
from app.models.user import User as UserModel
from app.models.focus import Focus as FocusModel, FocusLevel
from app.schemas import focus as focus_schema

router = APIRouter(prefix="/focus", tags=["Focus Mode"])
THRESHOLDS = {
    FocusLevel.beginner: 0.70,
    FocusLevel.intermediate: 0.85,
    FocusLevel.athlete: 0.95
}

@router.post("/", response_model=focus_schema.Focus)
def set_focus_level(
    focus_data: focus_schema.FocusUpdate,
    current_user: dict = Depends(security.get_current_user),
    db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    focus = db.query(FocusModel).filter(FocusModel.user_id == user.id).first()

    if focus:
        focus.level = focus_data.level
    else:
        focus = FocusModel(user_id=user.id, level=focus_data.level, thresholds=THRESHOLDS)
        db.add(focus)
        
    db.commit()
    db.refresh(focus)
    return focus

@router.get("/", response_model=focus_schema.Focus)
def get_focus_level(
    current_user: dict = Depends(security.get_current_user),
    db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    focus = db.query(FocusModel).filter(FocusModel.user_id == user.id).first()
    if not focus:
        focus = FocusModel(user_id=user.id, thresholds=THRESHOLDS)
        db.add(focus)
        db.commit()
        db.refresh(focus)
    return focus

import uuid
# app/routers/squads.py
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.core import security
from app.core.database import get_db
from app.models.user import User as UserModel
from app.models.social import Squad as SquadModel, SquadMember
from app.schemas import social as social_schema
import uuid

router = APIRouter(prefix="/squads", tags=["Squads"])

@router.post("/", response_model=social_schema.Squad, status_code=status.HTTP_201_CREATED)
def create_squad(
    squad_data: social_schema.SquadCreate,
    current_user: dict = Depends(security.get_current_user),
    db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    squad = SquadModel(**squad_data.dict(), owner_user_id=user.id)
    db.add(squad)
    db.commit()
    db.refresh(squad)
    
    # Automatically add the owner as the first member (and admin)
    member = SquadMember(squad_id=squad.id, user_id=user.id, role="admin")
    db.add(member)
    db.commit()
    return squad

@router.post("/{squad_id}/join", status_code=status.HTTP_201_CREATED)
def join_squad(
    squad_id: uuid.UUID,
    current_user: dict = Depends(security.get_current_user),
    db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    # Logic to check squad privacy, if user is already a member, etc.
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    member = SquadMember(squad_id=squad_id, user_id=user.id)
    db.add(member)
    db.commit()
    return {"message": "Successfully joined squad"}

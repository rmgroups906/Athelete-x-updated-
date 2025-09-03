import uuid
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.core import security
from app.core.database import get_db
from app.models.user import User as UserModel
from app.models.profile import Profile as ProfileModel, Health as HealthModel
from app.models.notification import Device as DeviceModel
from app.schemas import profile as profile_schema
from app.schemas.notification import DeviceCreate

router = APIRouter(tags=["Profiles & Health"])


# Profile endpoints
@router.post("/profile/me", response_model=profile_schema.Profile)
def create_or_update_profile(
        profile_data: profile_schema.ProfileCreate,
        current_user: dict = Depends(security.get_current_user),
        db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")

    profile = db.query(ProfileModel).filter(ProfileModel.user_id == user.id).first()
    if profile:  # Update existing profile
        for key, value in profile_data.dict(exclude_unset=True).items():
            setattr(profile, key, value)
    else:  # Create new profile
        profile = ProfileModel(**profile_data.dict(), user_id=user.id)
        db.add(profile)

    db.commit()
    db.refresh(profile)
    return profile


@router.get("/profile/me", response_model=profile_schema.Profile)
def get_user_profile(
        current_user: dict = Depends(security.get_current_user),
        db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")

    profile = db.query(ProfileModel).filter(ProfileModel.user_id == user.id).first()
    if not profile:
        raise HTTPException(status_code=404, detail="Profile not found")

    return profile


# Health endpoints
@router.post("/health/me", response_model=profile_schema.Health, status_code=status.HTTP_201_CREATED)
def add_health_record(
        health_data: profile_schema.HealthCreate,
        current_user: dict = Depends(security.get_current_user),
        db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")

    health_record = HealthModel(**health_data.dict(), user_id=user.id)
    db.add(health_record)
    db.commit()
    db.refresh(health_record)
    return health_record


# Device registration endpoints
@router.post("/me/devices", status_code=status.HTTP_201_CREATED)
def register_device(
        device_data: DeviceCreate,
        current_user: dict = Depends(security.get_current_user),
        db: Session = Depends(get_db)
):
    user = db.query(UserModel).filter(UserModel.email == current_user["email"]).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")

    # Remove old device with same token
    existing_device = db.query(DeviceModel).filter(DeviceModel.token == device_data.token).first()
    if existing_device:
        db.delete(existing_device)
        db.commit()

    device = DeviceModel(user_id=user.id, token=device_data.token)
    db.add(device)
    db.commit()
    return {"message": "Device registered successfully"}

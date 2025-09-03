import uuid
from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.security import get_current_admin_user # Only admins can create accounts
from app.models.corporate import CorporateAccount as CorporateModel
from app.schemas import corporate as corporate_schema

router = APIRouter(prefix="/corporate", tags=["B2B / Corporate"])

@router.post("/accounts", response_model=corporate_schema.CorporateAccount, status_code=status.HTTP_201_CREATED, dependencies=[Depends(get_current_admin_user)])
def create_corporate_account(
    account_data: corporate_schema.CorporateAccountCreate,
    db: Session = Depends(get_db)
):
    account = CorporateModel(**account_data.dict())
    db.add(account)
    db.commit()
    db.refresh(account)
    return account

@router.post("/accounts/{account_id}/invite", status_code=status.HTTP_202_ACCEPTED)
def invite_user_to_corporate_account(
    account_id: str,
    invite_data: corporate_schema.CorporateInvite,
    # In a real app, this would check for a corporate admin role, not a platform admin
    current_user: dict = Depends(get_current_admin_user)
):
    # In a real implementation:
    # 1. Create a CorporateInvite record in the DB with a unique token.
    # 2. Enqueue a background task to send an email with the invite link.
    print(f"Simulating sending invite to {invite_data.email} for account {account_id}")
    return {"message": "Invite has been sent."}

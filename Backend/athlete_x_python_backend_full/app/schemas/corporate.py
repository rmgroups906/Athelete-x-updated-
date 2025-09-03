from pydantic import BaseModel

class CorporateAccount(BaseModel):
    name: str
    email: str | None = None

class CorporateAccountCreate(CorporateAccount):
    pass

class CorporateInvite(BaseModel):
    email: str
    message: str | None = None

import uuid
from fastapi import HTTPException, status
def require_admin(user):
    if not user or getattr(user, 'role', None) != 'admin':
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Admin access required")

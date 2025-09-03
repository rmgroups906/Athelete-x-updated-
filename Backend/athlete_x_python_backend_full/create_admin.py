import uuid
from app.core.database import SessionLocal
from app.models.user import User, UserRole
from app.core.security import hash_password
import uuid
def create_admin(email, password, name='Admin'):
    db = SessionLocal()
    u = User(email=email, name=name, password_hash=hash_password(password), role=UserRole.admin)
    db.add(u); db.commit(); db.refresh(u)
    print('Created admin', u.id)
if __name__ == '__main__':
    create_admin('admin@example.com', 'adminpass', 'Admin User')

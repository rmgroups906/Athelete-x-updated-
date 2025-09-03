import uuid
# app/services/notification_service.py
import uuid
from sqlalchemy.orm import Session
from app.models.notification import Notification, Device
from app.models.user import User
from app.core.queue import queue
from app.tasks import send_email_notification, send_push_notification

def create_notification(db: Session, user_id: uuid.UUID, message: str):
    """Creates an in-app notification and dispatches email/push tasks."""
    # 1. Create the in-app notification record (audit log / inbox)
    db_notification = Notification(user_id=user_id, message=message)
    db.add(db_notification)
    db.commit()
    db.refresh(db_notification)
    
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        return
    
    # 2. Enqueue background job for email
    # (Add user preference check here in a real app)
    queue.enqueue(send_email_notification, user.email, "New Notification from AthleteX", message)
    
    # 3. Enqueue background job(s) for push notifications
    devices = db.query(Device).filter(Device.user_id == user_id).all()
    for device in devices:
        queue.enqueue(send_push_notification, device.token, "AthleteX", message)
        
    return db_notification

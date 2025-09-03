import uuid
from fastapi import FastAPI, Depends
from sqlalchemy import text
from sqlalchemy.orm import Session
import redis
import socketio

from app.core.database import get_db
from app.core.redis_client import get_redis_client
from app.routers.websockets import sio

from app.routers import (
    auth, payments, challenges, workouts, ai, profiles,
    focus, squads, admin, corporate, notifications
)

# Create FastAPI instance
fastapi_app = FastAPI(
    title="AI Workout API",
    description="Backend API for AI-powered workouts and more",
    version="1.0.0",
)

# Routers
fastapi_app.include_router(auth.router, tags=["Auth"])
fastapi_app.include_router(payments.router, prefix="/payments", tags=["Payments"])
fastapi_app.include_router(challenges.router, tags=["Challenges"])
fastapi_app.include_router(workouts.router, tags=["Workouts"])
fastapi_app.include_router(ai.router, tags=["AI"])  # Ensure /ai prefix
fastapi_app.include_router(profiles.router, prefix="/profiles-alt", tags=["ProfilesAlt"])
fastapi_app.include_router(focus.router, tags=["Focus"])
fastapi_app.include_router(squads.router, tags=["Squads"])
fastapi_app.include_router(admin.router, tags=["Admin"])
fastapi_app.include_router(corporate.router, tags=["Corporate"])
fastapi_app.include_router(notifications.router, tags=["Notifications"])


# Health check
@fastapi_app.get("/healthz")
def health_check(
    db: Session = Depends(get_db),
    r: redis.Redis = Depends(get_redis_client),
):
    """
    Checks connectivity to the database and Redis.
    """
    db_status = "error"
    redis_status = "error"

    try:
        db.execute(text("SELECT 1"))
        db_status = "ok"
    except Exception as e:
        print(f"[Healthz] Database check failed: {e}")

    try:
        r.ping()
        redis_status = "ok"
    except Exception as e:
        print(f"[Healthz] Redis check failed: {e}")

    return {"database": db_status, "redis": redis_status}


# Root route
@fastapi_app.get("/")
def root():
    return {"ok": True, "message": "AI Workout API is running 🚀"}


# Mount Socket.IO on top of FastAPI
app = socketio.ASGIApp(sio, other_asgi_app=fastapi_app)

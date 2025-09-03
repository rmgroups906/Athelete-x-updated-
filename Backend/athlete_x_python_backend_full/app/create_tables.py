# create_tables.py

from sqlalchemy import create_engine
from app.core.database import Base, engine

# Import all models so they are registered with SQLAlchemy's Base
from app.models import (
    audit,
    corporate,
    focus,
    leaderboard,
    notification,
    payment,
    profile,
    social,
    trainer,
    user,
    workout,
)

def create_all_tables():
    print("Creating database tables...")
    Base.metadata.create_all(bind=engine)
    print("✅ Tables created successfully!")

if __name__ == "__main__":
    create_all_tables()

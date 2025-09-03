import os
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.ext.declarative import declarative_base

# 1. Database URL Configuration
# Reads the PostgreSQL connection string from environment variables.
# A default value is provided for local development convenience.
DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://postgres:admin@localhost:5432/athlete_x")

# 2. SQLAlchemy Engine
# The engine is the core interface to the database, managing connections.
engine = create_engine(DATABASE_URL)

# 3. SessionLocal Class
# This is a factory for creating new database sessions. Each instance of SessionLocal
# will be a single database session. This is not the session itself.
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# 4. Declarative Base
# We will inherit from this class to create each of the ORM models (the database tables/classes).
Base = declarative_base()

# 5. Dependency for FastAPI
def get_db():
    """
    A FastAPI dependency that creates and yields a new database session
    for each request, and ensures the session is closed afterward.
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
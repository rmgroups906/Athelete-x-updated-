import uuid
from app.core.redis_client import get_redis_client
from typing import Optional, Dict, Any

# use a prefix for Redis keys to avoid collisions
WORKOUT_STATE_PREFIX = "focus:state:"

def initialize_workout_state(workout_id: str):
    """Creates an initial state for a new workout session in Redis."""
    redis = get_redis_client()
    key = f"{WORKOUT_STATE_PREFIX}{workout_id}"
    redis.hset(key, mapping={
        "rep_count": 0,
        "streak": 0,
        "last_rep_valid": 0  # Use 0 for false, 1 for true
    })
    #set an expiration time for the key to auto-clean stale sessions
    redis.expire(key, 3600)  # Expire after 1 hour

def update_rep_count(workout_id: str, is_rep_valid: bool) -> Optional[Dict[str, Any]]:
    """Updates the rep count and streak based on AI validation."""
    redis = get_redis_client()
    key = f"{WORKOUT_STATE_PREFIX}{workout_id}"

    # check if the key exists before trying to update it
    if not redis.exists(key):
        return None

    if is_rep_valid:
        # use a pipeline for atomic operations
        pipe = redis.pipeline()
        pipe.hincrby(key, "rep_count", 1)
        pipe.hincrby(key, "streak", 1)
        pipe.hset(key, "last_rep_valid", 1)
        pipe.execute()
    else:
        # important: Use a single hset with a mapping for efficiency
        redis.hset(key, mapping={
            "streak": 0,
            "last_rep_valid": 0
        })

    return get_workout_state(workout_id)

def get_workout_state(workout_id: str) -> Optional[Dict[str, Any]]:
    """
    Retrieves the current state of a workout session from Redis.
    Returns None if the workout state does not exist.
    """
    redis = get_redis_client()
    key = f"{WORKOUT_STATE_PREFIX}{workout_id}"
    state = redis.hgetall(key)

    # fix 1: Handle the case where the key doesn't exist
    if not state:
        return None

    # fix 2: Decode byte keys and values to strings before converting to int
    return {k.decode('utf-8'): int(v.decode('utf-8')) for k, v in state.items()}

def cleanup_workout_state(workout_id: str):
    """Deletes the workout session state from Redis."""
    redis = get_redis_client()
    key = f"{WORKOUT_STATE_PREFIX}{workout_id}"
    redis.delete(key)

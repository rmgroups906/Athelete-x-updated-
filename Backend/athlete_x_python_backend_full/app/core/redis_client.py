import uuid
import redis
import os
from redis.exceptions import ConnectionError
REDIS_URL = os.getenv('REDIS_URL', 'redis://localhost:6379')# get redis url from environment variables,default for local development
try:
    # The decode_responses=True makes the client return strings instead of bytes
    redis_client = redis.from_url(REDIS_URL, decode_responses=True)
    redis_client.ping()# Ping the server to check the connection
    print("Successfully connected to Redis.")
except ConnectionError as e:
    print(f"Could not connect to Redis: {e}")
    redis_client = None
def get_redis_client():
    """
    Returns the shared Redis client instance.
    Raises an exception if the connection is not available.
    """
    if redis_client is None:
        raise ConnectionError("Redis client is not available.")
    return redis_client

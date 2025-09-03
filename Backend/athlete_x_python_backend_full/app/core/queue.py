import uuid
from redis import from_url
from rq import Queue
import os
# get redis url from environment variable
REDIS_URL = os.getenv('REDIS_URL', 'redis://localhost:6379')
redis_conn = from_url(REDIS_URL)# establish a connection toredis
# create a default queue #the default queue is used unless another is specified.

queue = Queue(connection=redis_conn)

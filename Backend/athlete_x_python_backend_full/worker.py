import uuid
import os
from redis import from_url
from rq import Worker, Queue
listen = ['default']
redis_url = os.getenv('REDIS_URL', 'redis://localhost:6379')

conn = from_url(redis_url)

if __name__ == '__main__':
    worker = Worker(listen, connection=conn)
    worker.work()

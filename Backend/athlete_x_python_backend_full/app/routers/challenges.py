import uuid
from fastapi import APIRouter, status
from pydantic import BaseModel
from app.core.queue import queue
from app.tasks import verify_workout_data

router = APIRouter()

class WorkoutSubmission(BaseModel):
    user_id: str
    raw_data_url: str

@router.post("/challenges/{challenge_id}/submit", status_code=status.HTTP_202_ACCEPTED)
def submit_for_challenge(challenge_id: str, submission: WorkoutSubmission):
    """
    Accepts a workout submission for a challenge and queues it for
    asynchronous verification.
    """
    # enqueue the job to be run by a worker.
    # the function 'verify_workout_data' and its arguments are passed to the queue.
    job = queue.enqueue(
        verify_workout_data,
        submission.user_id,
        submission.raw_data_url,
        job_timeout=300 # optional: max time in seconds the job can run
    )

    return {
        "message": "Workout submission received and queued for verification.",
        "challenge_id": challenge_id,
        "job_id": job.id
    }

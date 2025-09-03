import uuid
from fastapi import APIRouter, Depends, status, HTTPException
from app.core import security
from app.core.queue import queue
from app.schemas import ai as ai_schema
from app.services import perxpility
from app.tasks import analyze_posture_batch

router = APIRouter(prefix="/ai", tags=["AI Integration"])


@router.post("/posture", response_model=ai_schema.PostureResponse)
async def get_realtime_feedback(
    request: ai_schema.PostureRequest,
    current_user: dict = Depends(security.get_current_user)
):
    """
    Endpoint for synchronous, real-time posture analysis.
    The response now includes structured feedback for frontend.
    """
    try:
        # 🔹 Call AI service
        result = await perxpility.analyze_posture_batch(request.frameData)

        # 🔹 Ensure consistent response format
        return {
            "feedback": result.get("feedback", "No feedback generated"),
            "repValid": result.get("repValid", False),
            "corrections": result.get("corrections", []),
            "confidence": result.get("confidence", 0.0)
        }

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Posture analysis failed: {str(e)}"
        )


@router.post("/batch", status_code=status.HTTP_202_ACCEPTED)
def queue_batch_analysis(
    request: ai_schema.BatchRequest,
    current_user: dict = Depends(security.get_current_user)
):
    """
    Endpoint for asynchronous, batch workout analysis.
    This queues the job and returns immediately.
    """
    job = queue.enqueue(
        analyze_posture_batch,
        request.workoutId,
        request.rawDataUrl,
        job_timeout="1h"  # Allow the job to run for up to 1 hour
    )

    return {
        "message": "Batch analysis has been queued.",
        "job_id": job.id,
        "workout_id": request.workoutId
    }

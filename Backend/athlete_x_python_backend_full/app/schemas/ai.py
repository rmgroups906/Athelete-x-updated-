from pydantic import BaseModel


class PostureRequest(BaseModel):
    frameData: str


class PostureResponse(BaseModel):
    repValid: bool
    corrections: str
    confidence: float


class BatchRequest(BaseModel):
    workoutId: str
    rawDataUrl: str

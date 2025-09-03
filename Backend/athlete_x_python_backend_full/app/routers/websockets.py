import uuid
import socketio

#create a Socket.IO Async Server instance
#the cors_allowed_origins='*' allows connections from any origin (for development).
#in production, you should restrict this to your frontend's domain.
sio = socketio.AsyncServer(async_mode='asgi', cors_allowed_origins='*')

# Define the '/live' namespace for workout sessions [cite: 169]
@sio.event(namespace='/live')
async def connect(sid, environ):
    print(f"Socket connected: {sid}")

@sio.event(namespace='/live')
async def disconnect(sid):
    print(f"Socket disconnected: {sid}")

@sio.event(namespace='/live')
async def join_workout(sid, data):
    """
    Client joins a workout session room.
    """
    workout_id = data.get('workoutId')
    if not workout_id:
        return
    
    # Place the user in a 'room' for this specific workout
    await sio.enter_room(sid, room=workout_id, namespace='/live')
    print(f"Client {sid} joined workout room: {workout_id}")
    
    # Acknowledge that the client has joined the room [cite: 171, 172]
    await sio.emit('joined', {'roomId': workout_id}, room=sid, namespace='/live')

@sio.event(namespace='/live')
async def frame(sid, data):
    """
    Receives a frame from the client for AI processing.
    """
    workout_id = data.get('workoutId')
    # In a real implementation, you would:
    # 1. Receive the frame data (keypoints, base64, etc.) [cite: 173]
    # 2. Send it to the Perxpility AI service for analysis.
    # 3. Use the AI response to generate feedback.
    
    # For now, we'll simulate the AI feedback loop.
    print(f"Received frame for workout: {workout_id}")
    
    # Simulate sending rep feedback back to the client [cite: 174]
    mock_feedback = {
        "repValid": True,
        "corrections": "Keep your back straight.",
        "score": 0.95
    }
    
    # Emit the feedback only to the room for this workout
    await sio.emit('rep_feedback', mock_feedback, room=workout_id, namespace='/live')
    
@sio.event(namespace='/live')
async def leave_workout(sid, data):
    """
    Client leaves a workout session room. [cite: 176]
    """
    workout_id = data.get('workoutId')
    if not workout_id:
        return
 
    await sio.leave_room(sid, room=workout_id, namespace='/live')
    print(f"Client {sid} left workout room: {workout_id}")   





from app.services import focus_service
from app.core.database import SessionLocal
from app.models.focus import Focus as FocusModel
from app.models.user import User as UserModel

# ... (connect, disconnect)

@sio.on('join_workout', namespace='/live')
async def join_workout(sid, data):
    # ... (existing code)
    focus_service.initialize_workout_state(workout_id) # Initialize Redis state
    # ... (existing code)

@sio.on('frame', namespace='/live')
async def frame(sid, data):
    workout_id = data.get('workoutId')
    user_email = data.get('user_email') # Client should send user identifier

    # Fetch user's focus level from Postgres
    db = SessionLocal()
    user = db.query(UserModel).filter(UserModel.email == user_email).first()
    focus_setting = db.query(FocusModel).filter(FocusModel.user_id == user.id).first()
    db.close()

    if not focus_setting: # Default to beginner if not set
        user_threshold = THRESHOLDS[FocusLevel.beginner]
    else:
        user_threshold = focus_setting.thresholds.get(focus_setting.level.value, 0.70)
    
    # Simulate AI feedback
    mock_feedback = {"confidence": 0.92, "corrections": "Keep your back straight."}
    
    # CORE FOCUS LOGIC: Compare AI confidence to user's threshold
    is_valid = mock_feedback["confidence"] >= user_threshold
    
    # Update state in Redis
    updated_state = focus_service.update_rep_count(workout_id, is_valid)
    
    # Create rich feedback for the client
    feedback_payload = {
        "repValid": is_valid,
        "corrections": mock_feedback["corrections"],
        "confidence": mock_feedback["confidence"],
        "repCount": updated_state.get("rep_count", 0),
        "streak": updated_state.get("streak", 0)
    }
    
    await sio.emit('rep_feedback', feedback_payload, room=workout_id, namespace='/live')

# ... (leave_workout)

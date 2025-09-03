import uuid
from fastapi import APIRouter, Depends, HTTPException, Request
from pydantic import BaseModel
import os
import stripe
import json
from ..utils.deps import get_current_user
from app.core.config import settings

stripe.api_key = os.getenv('STRIPE_SECRET_KEY', '') or settings.PERXPILITY_API_KEY or ''  # temp reuse env if not set

router = APIRouter()

class CreateCheckout(BaseModel):
    price_id: str

@router.post("/create-checkout-session")
def create_checkout(data: CreateCheckout, current=Depends(get_current_user)):
    if not stripe.api_key:
        raise HTTPException(status_code=500, detail="Stripe not configured")
    try:
        session = stripe.checkout.Session.create(
            payment_method_types=['card'],
            mode='subscription',
            line_items=[{'price': data.price_id, 'quantity': 1}],
            success_url='https://example.com/success?session_id={CHECKOUT_SESSION_ID}',
            cancel_url='https://example.com/cancel',
            metadata={'user_id': str(current.id)}
        )
        return {'sessionId': session.id, 'url': session.url}
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.post("/webhook")
async def stripe_webhook(request: Request):
    payload = await request.body()
    sig = request.headers.get('stripe-signature')
    webhook_secret = os.getenv('STRIPE_WEBHOOK_SECRET', '')
    try:
        event = stripe.Event.construct_from(json.loads(payload.decode('utf-8')), stripe.api_key)
    except Exception as e:
        raise HTTPException(status_code=400, detail="Invalid payload")
    # handle event types: invoice.paid, customer.subscription.updated, etc.
    return {"received": True}

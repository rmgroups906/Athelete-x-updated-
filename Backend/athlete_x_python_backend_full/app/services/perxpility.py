import os
import json
import httpx
import base64
from io import BytesIO
from PIL import Image
from fastapi import HTTPException, status
from typing import Dict


PPLX_API_KEY = os.getenv("PPLX_API_KEY")  # only from env for safety
PPLX_API_URL = "https://api.perplexity.ai/chat/completions"


def decode_base64_to_image(base64_string):
    image_data = base64.b64decode(base64_string)
    image = Image.open(BytesIO(image_data))
    # If you want, you can validate or preprocess the image here
    return image


async def analyze_posture_batch(frame_data: str) -> Dict:
    """
    Sends a single base64 frame to Perplexity API for analysis.
    Always returns a safe JSON structure with:
    repValid (bool), corrections (str), confidence (float).
    """
    if not PPLX_API_KEY:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Perplexity API key is not configured."
        )

    # Optional: Decode base64 here to verify correct image data is received
    try:
        _ = decode_base64_to_image(frame_data)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Invalid base64 image data provided: {str(e)}"
        )

    headers = {
        "Authorization": f"Bearer {PPLX_API_KEY}",
        "Content-Type": "application/json"
    }

    # Prepare the image in the required data URI format for Perplexity
    data_url = f"data:image/png;base64,{frame_data}"

    payload = {
        "model": "sonar-pro",
        "messages": [
            {
                "role": "system",
                "content": "You are an expert fitness trainer. Analyze posture images."
            },
            {
                "role": "user",
                "content": [
                    {
                        "type": "text",
                        "text": "Please analyze posture and respond ONLY as JSON with keys: repValid (true/false), corrections (string), confidence (0.0–1.0)."
                    },
                    {
                        "type": "image_url",
                        "image_url": {
                            "url": data_url
                        }
                    }
                ]
            }
        ],
        "temperature": 0.2,
        "max_tokens": 256
    }

    async with httpx.AsyncClient(timeout=30.0) as client:
        try:
            response = await client.post(PPLX_API_URL, headers=headers, json=payload)
            response.raise_for_status()
            data = response.json()

            print("=== RAW PERPLEXITY RESPONSE ===")
            print(json.dumps(data, indent=2))

            choices = data.get("choices", [])
            if not choices:
                raise HTTPException(
                    status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                    detail=f"Perplexity API returned unexpected response: {data}"
                )

            content = choices[0].get("message", {}).get("content", "").strip()

            feedback = None
            try:
                if content.startswith("```
                    content = content.strip("` \n").split("json")[-1].strip()
                feedback = json.loads(content)
            except json.JSONDecodeError:
                pass

            safe_feedback = {
                "repValid": bool(feedback.get("repValid")) if feedback else False,
                "corrections": str(feedback.get("corrections")) if feedback else "Could not analyze posture.",
                "confidence": float(feedback.get("confidence")) if feedback else 0.0,
            }

            return safe_feedback

        except httpx.HTTPStatusError as e:
            raise HTTPException(
                status_code=e.response.status_code,
                detail=f"Error from Perplexity API: {e.response.text}"
            )
        except httpx.RequestError:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Could not connect to the Perplexity API."
            )

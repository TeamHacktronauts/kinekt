import json
from fastapi import FastAPI, Request, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.config import settings
from app.schemas import (
    SessionTelemetry,
    SessionAnalysisResponse,
    RestQARequest,
    RestQAResponse,
    CoachClientSummary
)
from app.services.ai_analyzer import analyze_session, answer_rest_qa
from app.services.firestore_service import get_coach_clients

app = FastAPI(
    title="Kinekt Cloud",
    description="Ultra-lean Google Cloud Run microservice for Kinekt Vernacular Edge Coach",
    version="1.0.0"
)

# Enable CORS for Kinekt Coach Web Dashboard
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.middleware("http")
async def enforce_payload_size_limit(request: Request, call_next):
    """
    Enforces DPDP Act 2023/2026 Zero-Video-Upload Guarantee.
    Rejects any request body exceeding 16KB with HTTP 413 Payload Too Large.
    Guarantees raw video/image frames can NEVER be ingested by this API.
    """
    if request.method in ["POST", "PUT", "PATCH"]:
        content_length = request.headers.get("content-length")
        if content_length and int(content_length) > settings.MAX_PAYLOAD_BYTES:
            return JSONResponse(
                status_code=status.HTTP_413_CONTENT_TOO_LARGE,
                content={
                    "error": "PAYLOAD_TOO_LARGE",
                    "detail": f"Payload exceeds {settings.MAX_PAYLOAD_BYTES} bytes (16KB limit). Zero-Video-Upload Guarantee strictly forbids transmitting video or raw images.",
                    "video_bytes_uploaded": 0
                }
            )
        
        # Read body to enforce limit even if Content-Length header is omitted or chunked
        body = await request.body()
        if len(body) > settings.MAX_PAYLOAD_BYTES:
            return JSONResponse(
                status_code=status.HTTP_413_CONTENT_TOO_LARGE,
                content={
                    "error": "PAYLOAD_TOO_LARGE",
                    "detail": f"Payload of {len(body)} bytes exceeds {settings.MAX_PAYLOAD_BYTES} bytes limit. Video and image uploads are strictly forbidden.",
                    "video_bytes_uploaded": 0
                }
            )
        
        # Store raw body length on state for credit audit tracking
        request.state.raw_payload_bytes = len(body)

    return await call_next(request)

@app.get("/health")
async def health_check():
    """Health check for Cloud Run scale-to-zero monitoring."""
    return {
        "status": "healthy",
        "service": "kinekt_cloud",
        "ai_provider": settings.AI_PROVIDER,
        "scale_to_zero_ready": True,
        "cdsco_compliance": "CDSCO 2026 General Wellness Safe Harbor Active",
        "dpdp_compliance": "Zero-Video-Upload Architecture Enforced (Max 16KB payload)",
        "max_payload_bytes": settings.MAX_PAYLOAD_BYTES
    }

@app.post("/v1/analyze-session", response_model=SessionAnalysisResponse)
async def analyze_session_endpoint(request: Request, telemetry: SessionTelemetry):
    """
    Analyzes compact 2KB kinematic session telemetry.
    Returns Form Score, vernacular alignment cues, progression, and credit audit.
    """
    raw_bytes = getattr(request.state, "raw_payload_bytes", 2048)
    return await analyze_session(telemetry, raw_bytes)

@app.post("/v1/rest-qa", response_model=RestQAResponse)
async def rest_qa_endpoint(request: Request, req: RestQARequest):
    """
    Answers post-set user questions grounded strictly in the set's 2KB telemetry.
    Supports English, Hindi, Bengali, and Hinglish.
    """
    raw_bytes = getattr(request.state, "raw_payload_bytes", 512)
    return await answer_rest_qa(req, raw_bytes)

@app.get("/v1/coach/{coach_code}/clients", response_model=list[CoachClientSummary])
async def get_coach_clients_endpoint(coach_code: str):
    """
    Aggregates linked clients' latest 2KB session telemetry for the Kinekt Coach portal.
    """
    return get_coach_clients(coach_code)

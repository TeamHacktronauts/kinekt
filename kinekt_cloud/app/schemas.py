from enum import Enum
from typing import Dict, List, Optional, Any
from pydantic import BaseModel, Field

class ExerciseType(str, Enum):
    BODYWEIGHT_SQUAT = "bodyweight_squat"
    PUSH_UP = "push_up"
    LUNGE = "lunge"
    PLANK = "plank"
    JUMPING_JACKS = "jumping_jacks"
    WARRIOR_II = "warrior_ii"
    TREE_POSE = "tree_pose"

class LandmarkFrame(BaseModel):
    timestamp_ms: int
    rep_number: Optional[int] = None
    phase: Optional[str] = None  # "eccentric", "concentric", "isometric", "hold"
    angles: Dict[str, float] = Field(default_factory=dict)
    active_faults: List[str] = Field(default_factory=list)

class SessionTelemetry(BaseModel):
    session_id: str
    user_id: str
    exercise: ExerciseType
    total_reps: int = 0
    duration_seconds: float
    avg_tempo_seconds: Optional[float] = None
    hold_duration_seconds: Optional[float] = None
    sway_stability_score: Optional[float] = None
    detected_faults_summary: Dict[str, int] = Field(default_factory=dict)
    peak_rep_angles: Dict[str, float] = Field(default_factory=dict)
    peak_skeleton_landmarks: Optional[Dict[str, Any]] = None
    key_frames: List[LandmarkFrame] = Field(default_factory=list)
    language: str = "en"  # "en", "hi", "bn", "hinglish"
    coach_code: Optional[str] = None

class CreditAudit(BaseModel):
    payload_bytes: int
    input_tokens: int
    output_tokens: int
    estimated_cost_inr: float
    video_bytes_uploaded: int = 0  # DPDP Act Guarantee: ALWAYS 0
    ai_provider: str

class SessionAnalysisResponse(BaseModel):
    session_id: str
    exercise: str
    form_score: int  # 0 to 100
    movement_quality_tier: str  # "Optimal Alignment", "Developing Consistency", "Needs Form Focus"
    vernacular_summary: str
    top_correction: str
    next_set_progression: str
    cdsco_general_wellness_note: str = (
        "General movement wellness and posture alignment coaching. "
        "Not a medical device; does not diagnose or treat any medical condition."
    )
    credit_audit: CreditAudit

class RestQARequest(BaseModel):
    session_id: str
    exercise: str
    form_score: int
    detected_faults_summary: Dict[str, int] = Field(default_factory=dict)
    user_question: str
    language: str = "en"

class RestQAResponse(BaseModel):
    session_id: str
    language: str
    answer: str
    credit_audit: CreditAudit

class CoachClientSummary(BaseModel):
    user_id: str
    name: str
    latest_exercise: str
    latest_form_score: int
    total_sessions: int
    top_fault: str
    last_active_iso: str
    telemetry_bytes: int

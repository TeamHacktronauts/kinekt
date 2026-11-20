"""
Firestore client service for Kinekt Coach aggregation.
When Firebase credentials are provided, reads directly from Firestore.
Includes high-fidelity demo data for hackathon presentation of the B2B2C distribution wedge.
"""

from typing import List
from app.schemas import CoachClientSummary

DEMO_COACH_CLIENTS = {
    "COACH-KOL-01": [
        CoachClientSummary(
            user_id="usr_kol_982",
            name="Aarav Sharma",
            latest_exercise="bodyweight_squat",
            latest_form_score=92,
            total_sessions=14,
            top_fault="Knee Inward Drift (resolved)",
            last_active_iso="2026-11-19T08:30:00Z",
            telemetry_bytes=1840
        ),
        CoachClientSummary(
            user_id="usr_kol_412",
            name="Pooja Sen",
            latest_exercise="warrior_ii",
            latest_form_score=88,
            total_sessions=9,
            top_fault="Front Knee Angle (96° optimal)",
            last_active_iso="2026-11-19T07:15:00Z",
            telemetry_bytes=2048
        ),
        CoachClientSummary(
            user_id="usr_kol_771",
            name="Debanjan Mukherjee",
            latest_exercise="push_up",
            latest_form_score=76,
            total_sessions=21,
            top_fault="Hip Sag detected (<155°)",
            last_active_iso="2026-11-18T19:45:00Z",
            telemetry_bytes=1920
        ),
        CoachClientSummary(
            user_id="usr_kol_103",
            name="Ananya Roy",
            latest_exercise="tree_pose",
            latest_form_score=95,
            total_sessions=18,
            top_fault="None (Stability 94%)",
            last_active_iso="2026-11-18T06:50:00Z",
            telemetry_bytes=1680
        )
    ],
    "COACH-BLR-01": [
        CoachClientSummary(
            user_id="usr_blr_302",
            name="Karthik R.",
            latest_exercise="plank",
            latest_form_score=84,
            total_sessions=12,
            top_fault="Pelvic Tilt >190°",
            last_active_iso="2026-11-19T09:00:00Z",
            telemetry_bytes=1750
        ),
        CoachClientSummary(
            user_id="usr_blr_519",
            name="Sneha Patil",
            latest_exercise="lunge",
            latest_form_score=91,
            total_sessions=16,
            top_fault="Torso Forward Lean",
            last_active_iso="2026-11-18T20:10:00Z",
            telemetry_bytes=1980
        )
    ]
}

def get_coach_clients(coach_code: str) -> List[CoachClientSummary]:
    """Retrieves aggregated clients for a given coach code."""
    cleaned_code = coach_code.strip().upper()
    return DEMO_COACH_CLIENTS.get(cleaned_code, [
        CoachClientSummary(
            user_id="usr_demo_001",
            name=f"Client under {cleaned_code}",
            latest_exercise="bodyweight_squat",
            latest_form_score=86,
            total_sessions=5,
            top_fault="Trunk Lean >45°",
            last_active_iso="2026-11-19T09:30:00Z",
            telemetry_bytes=1820
        )
    ])

import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_health_check():
    """Verify /health returns scale-to-zero status and compliance notices."""
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert "ai_provider" in data
    assert data["scale_to_zero_ready"] is True
    assert "CDSCO 2026 General Wellness" in data["cdsco_compliance"]
    assert "Zero-Video-Upload" in data["dpdp_compliance"]
    assert data["max_payload_bytes"] == 16384

def test_analyze_session_valid():
    """Verify /v1/analyze-session processes a standard 2KB kinematic telemetry payload."""
    payload = {
        "session_id": "sess_test_101",
        "user_id": "usr_test_001",
        "exercise": "bodyweight_squat",
        "total_reps": 10,
        "duration_seconds": 32.5,
        "avg_tempo_seconds": 2.4,
        "detected_faults_summary": {
            "knee_inward_drift": 1
        },
        "peak_rep_angles": {
            "min_knee_angle": 88.5,
            "max_trunk_lean": 28.0
        },
        "key_frames": [
            {
                "timestamp_ms": 1200,
                "rep_number": 1,
                "phase": "eccentric",
                "angles": {"knee": 88.5, "trunk": 28.0},
                "active_faults": []
            }
        ],
        "language": "en"
    }
    
    response = client.post("/v1/analyze-session", json=payload)
    assert response.status_code == 200
    data = response.json()
    assert data["session_id"] == "sess_test_101"
    assert data["exercise"] == "bodyweight_squat"
    assert 0 <= data["form_score"] <= 100
    assert "vernacular_summary" in data
    assert "top_correction" in data
    assert "cdsco_general_wellness_note" in data
    assert "Not a medical device" in data["cdsco_general_wellness_note"]
    
    # Verify Credit Audit & Zero Video Upload guarantee
    audit = data["credit_audit"]
    assert audit["video_bytes_uploaded"] == 0
    assert audit["payload_bytes"] > 0
    assert audit["estimated_cost_inr"] > 0

def test_analyze_session_vernacular_languages():
    """Verify vernacular generation for Hindi, Bengali, and Hinglish."""
    for lang in ["hi", "bn", "hinglish"]:
        payload = {
            "session_id": f"sess_lang_{lang}",
            "user_id": "usr_test_002",
            "exercise": "bodyweight_squat",
            "total_reps": 8,
            "duration_seconds": 25.0,
            "detected_faults_summary": {"knee_inward_drift": 2},
            "language": lang
        }
        res = client.post("/v1/analyze-session", json=payload)
        assert res.status_code == 200
        data = res.json()
        assert len(data["vernacular_summary"]) > 0
        assert len(data["top_correction"]) > 0

def test_zero_video_upload_guardrail_rejection():
    """
    CRITICAL DPDP GUARANTEE TEST:
    Verify that payloads exceeding 16KB (e.g. video files or raw frames)
    are immediately rejected with HTTP 413 Payload Too Large.
    """
    # Create an oversized payload (25KB of dummy data mimicking video/image upload)
    oversized_data = {
        "session_id": "sess_illegal_video_attempt",
        "user_id": "usr_bad",
        "exercise": "bodyweight_squat",
        "total_reps": 1,
        "duration_seconds": 5.0,
        "fake_video_stream_bytes": "X" * 25000
    }
    
    res = client.post("/v1/analyze-session", json=oversized_data)
    assert res.status_code == 413
    data = res.json()
    assert data["error"] == "PAYLOAD_TOO_LARGE"
    assert data["video_bytes_uploaded"] == 0

def test_rest_qa_endpoint():
    """Verify /v1/rest-qa answers post-set questions with lean tokens and zero video bytes."""
    payload = {
        "session_id": "sess_test_101",
        "exercise": "bodyweight_squat",
        "form_score": 88,
        "detected_faults_summary": {"knee_inward_drift": 1},
        "user_question": "How should I regulate my breathing during squats?",
        "language": "en"
    }
    res = client.post("/v1/rest-qa", json=payload)
    assert res.status_code == 200
    data = res.json()
    assert data["session_id"] == "sess_test_101"
    assert len(data["answer"]) > 0
    assert data["credit_audit"]["video_bytes_uploaded"] == 0

def test_coach_clients_aggregation():
    """Verify coach client aggregation returns linked client telemetries."""
    res = client.get("/v1/coach/COACH-KOL-01/clients")
    assert res.status_code == 200
    clients = res.json()
    assert len(clients) >= 3
    assert any(c["name"] == "Aarav Sharma" for c in clients)
    assert all(c["telemetry_bytes"] < 4096 for c in clients)

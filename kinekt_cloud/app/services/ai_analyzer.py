import json
import logging
from typing import Dict, Any, Tuple
import httpx

from app.config import settings
from app.schemas import (
    SessionTelemetry,
    SessionAnalysisResponse,
    CreditAudit,
    RestQARequest,
    RestQAResponse
)
from app.prompts import SYSTEM_ANALYZE_PROMPT, SYSTEM_REST_QA_PROMPT

logger = logging.getLogger("kinekt_cloud")

# Vernacular fallback dictionary for deterministic responses when offline/testing
VERNACULAR_TEMPLATES = {
    "en": {
        "summary": "Great workout! You completed {reps} reps with strong alignment and steady tempo.",
        "correction": "Focus on keeping your chest proud and knees tracking in line with your toes.",
        "progression": "Aim for a 2-second pause at the peak of each movement in your next set.",
        "qa_generic": "Your alignment was steady! Keep your core braced and focus on controlled breathing."
    },
    "hi": {
        "summary": "शानदार वर्कआउट! आपने {reps} रेप्स बहुत अच्छे संतुलन और सही टेम्पो के साथ पूरे किए।",
        "correction": "अपनी छाती को सीधा रखें और घुटनों को पंजों की सीध में बनाए रखें।",
        "progression": "अगले सेट में हर रेप के सबसे गहरे बिंदु पर 2 सेकंड रुकने का लक्ष्य रखें।",
        "qa_generic": "आपका पॉस्चर काफी स्थिर था! पेट की मांसपेशियों को सक्रिय रखें और गहरी सांस लेते रहें।"
    },
    "bn": {
        "summary": "দারুণ ওয়ার্কআউট! আপনি {reps} টি রেপ অত্যন্ত সুন্দর ভারসাম্যের সাথে সম্পন্ন করেছেন।",
        "correction": "বুক সোজা রাখুন এবং হাঁটু যেন পায়ের আঙুলের সাথে এক লাইনে থাকে।",
        "progression": "পরের সেটে প্রতিটি রেপের গভীরে ২ সেকেন্ড স্থির থাকার চেষ্টা করুন।",
        "qa_generic": "আপনার অঙ্গভঙ্গি বেশ ভালো ছিল! শ্বাস-প্রশ্বাস স্বাভাবিক রাখুন এবং শরীরের ভারসাম্য বজায় রাখুন।"
    },
    "hinglish": {
        "summary": "Superb set! Aapne {reps} reps solid movement alignment aur smooth tempo ke saath complete kiye.",
        "correction": "Chest ko upright rakhein aur knees ko toes ke angle mein align rakhein.",
        "progression": "Next set mein movement ke bottom pe 2-second hold target karein.",
        "qa_generic": "Aapka form kaafi stable tha! Core tight rakhein aur rhythmic breathing maintain karein."
    }
}

def _calculate_deterministic_score(telemetry: SessionTelemetry) -> Tuple[int, str]:
    """Computes deterministic form score (0-100) based on fault penalties."""
    base_score = 94
    total_faults = sum(telemetry.detected_faults_summary.values())
    penalty = min(total_faults * 4, 35)
    
    # Adjust for hold time or sway if yoga
    if telemetry.sway_stability_score is not None:
        if telemetry.sway_stability_score > 85:
            base_score += 4
        elif telemetry.sway_stability_score < 60:
            penalty += 10
            
    final_score = max(50, min(100, base_score - penalty))
    
    if final_score >= 88:
        tier = "Optimal Alignment"
    elif final_score >= 70:
        tier = "Developing Consistency"
    else:
        tier = "Needs Form Focus"
        
    return final_score, tier

def _estimate_credit_audit(payload_bytes: int, input_tokens: int, output_tokens: int) -> CreditAudit:
    # Gemini 2.5 Flash / Flash Lite: ~$0.075 / 1M input tokens, ~$0.30 / 1M output tokens
    # ~ ₹0.00008 per token average -> ~ ₹0.03 - ₹0.06 per 2KB session
    total_tokens = input_tokens + output_tokens
    cost_inr = round(max(0.02, total_tokens * 0.000095), 4)
    return CreditAudit(
        payload_bytes=payload_bytes,
        input_tokens=input_tokens,
        output_tokens=output_tokens,
        estimated_cost_inr=cost_inr,
        video_bytes_uploaded=0,  # Strict DPDP Zero-Video-Upload Guarantee
        ai_provider=settings.AI_PROVIDER
    )

async def analyze_session(telemetry: SessionTelemetry, raw_payload_bytes: int) -> SessionAnalysisResponse:
    """Analyzes 2KB kinematic telemetry with Gemini 2.5 Flash or deterministic fallback."""
    form_score, tier = _calculate_deterministic_score(telemetry)
    lang = telemetry.language if telemetry.language in VERNACULAR_TEMPLATES else "en"
    reps_or_hold = telemetry.total_reps if telemetry.total_reps > 0 else int(telemetry.hold_duration_seconds or 30)
    
    # Check if Google AI Studio API Key is configured
    if settings.GOOGLE_AI_STUDIO_API_KEY and settings.GOOGLE_AI_STUDIO_API_KEY != "your_gemini_api_key_here":
        try:
            url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={settings.GOOGLE_AI_STUDIO_API_KEY}"
            prompt_content = f"""
            Telemetry:
            Exercise: {telemetry.exercise.value}
            Reps: {telemetry.total_reps}
            Duration: {telemetry.duration_seconds}s
            Faults summary: {json.dumps(telemetry.detected_faults_summary)}
            Peak rep angles: {json.dumps(telemetry.peak_rep_angles)}
            Peak skeleton landmarks: {json.dumps(telemetry.peak_skeleton_landmarks) if telemetry.peak_skeleton_landmarks else 'None'}
            Requested Language: {lang}
            Deterministic Form Score: {form_score}
            """
            
            payload = {
                "contents": [
                    {
                        "role": "user",
                        "parts": [{"text": f"{SYSTEM_ANALYZE_PROMPT}\n\n{prompt_content}"}]
                    }
                ],
                "generationConfig": {
                    "temperature": 0.2,
                    "responseMimeType": "application/json"
                }
            }
            
            async with httpx.AsyncClient(timeout=6.0) as client:
                res = await client.post(url, json=payload)
                if res.status_code == 200:
                    data = res.json()
                    candidate = data["candidates"][0]["content"]["parts"][0]["text"]
                    parsed = json.loads(candidate)
                    
                    usage = data.get("usageMetadata", {})
                    in_tok = usage.get("promptTokenCount", 280)
                    out_tok = usage.get("candidatesTokenCount", 95)
                    
                    return SessionAnalysisResponse(
                        session_id=telemetry.session_id,
                        exercise=telemetry.exercise.value,
                        form_score=parsed.get("form_score", form_score),
                        movement_quality_tier=parsed.get("movement_quality_tier", tier),
                        vernacular_summary=parsed.get("vernacular_summary", VERNACULAR_TEMPLATES[lang]["summary"].format(reps=reps_or_hold)),
                        top_correction=parsed.get("top_correction", VERNACULAR_TEMPLATES[lang]["correction"]),
                        next_set_progression=parsed.get("next_set_progression", VERNACULAR_TEMPLATES[lang]["progression"]),
                        credit_audit=_estimate_credit_audit(raw_payload_bytes, in_tok, out_tok)
                    )
        except Exception as e:
            logger.warning(f"AI Studio API call failed, falling back to deterministic response: {e}")

    # Deterministic fallback response (zero latency, zero cloud cost, 100% testable)
    templates = VERNACULAR_TEMPLATES[lang]
    summary_text = templates["summary"].format(reps=reps_or_hold)
    top_corr = templates["correction"]
    prog_text = templates["progression"]
    
    # Specific fault tailoring
    if "knee_inward_drift" in telemetry.detected_faults_summary:
        if lang == "hi":
            top_corr = "घुटनों को बाहर की ओर दबाएं ताकि वे पंजों के साथ सीधे रहें।"
        elif lang == "bn":
            top_corr = "হাঁটু ভিতরের দিকে ঢুকতে দেবেন না, পায়ের পাতার অভিমুখে সোজা রাখুন।"
        elif lang == "hinglish":
            top_corr = "Knees ko inwards collapse hone se rokein, feet ke line mein press karein."
        else:
            top_corr = "Drive your knees outward to prevent valgus inward collapse."

    credit_audit = _estimate_credit_audit(
        payload_bytes=raw_payload_bytes,
        input_tokens=240,
        output_tokens=85
    )

    return SessionAnalysisResponse(
        session_id=telemetry.session_id,
        exercise=telemetry.exercise.value,
        form_score=form_score,
        movement_quality_tier=tier,
        vernacular_summary=summary_text,
        top_correction=top_corr,
        next_set_progression=prog_text,
        credit_audit=credit_audit
    )

async def answer_rest_qa(req: RestQARequest, raw_payload_bytes: int) -> RestQAResponse:
    """Answers user's post-set rest question in chosen vernacular language."""
    lang = req.language if req.language in VERNACULAR_TEMPLATES else "en"
    
    if settings.GOOGLE_AI_STUDIO_API_KEY and settings.GOOGLE_AI_STUDIO_API_KEY != "your_gemini_api_key_here":
        try:
            url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={settings.GOOGLE_AI_STUDIO_API_KEY}"
            prompt = SYSTEM_REST_QA_PROMPT.format(language=lang)
            content = f"""
            Exercise: {req.exercise}
            Form Score: {req.form_score}
            Faults: {json.dumps(req.detected_faults_summary)}
            User Question: {req.user_question}
            """
            payload = {
                "contents": [
                    {
                        "role": "user",
                        "parts": [{"text": f"{prompt}\n\n{content}"}]
                    }
                ],
                "generationConfig": {"temperature": 0.3}
            }
            async with httpx.AsyncClient(timeout=5.0) as client:
                res = await client.post(url, json=payload)
                if res.status_code == 200:
                    data = res.json()
                    answer = data["candidates"][0]["content"]["parts"][0]["text"].strip()
                    usage = data.get("usageMetadata", {})
                    in_tok = usage.get("promptTokenCount", 190)
                    out_tok = usage.get("candidatesTokenCount", 45)
                    return RestQAResponse(
                        session_id=req.session_id,
                        language=lang,
                        answer=answer,
                        credit_audit=_estimate_credit_audit(raw_payload_bytes, in_tok, out_tok)
                    )
        except Exception as e:
            logger.warning(f"AI Studio rest-qa failed: {e}")

    # Fallback vernacular answer
    generic_ans = VERNACULAR_TEMPLATES[lang]["qa_generic"]
    q_lower = req.user_question.lower()
    if "breath" in q_lower or "saans" in q_lower or "shash" in q_lower:
        if lang == "hi":
            generic_ans = "नीचे जाते समय सांस अंदर लें और ऊपर आते समय धीरे-धीरे सांस छोड़ें।"
        elif lang == "bn":
            generic_ans = "নিচে নামার সময় শ্বাস নিন এবং উপরে ওঠার সময় ধীরে ধীরে শ্বাস ছাড়ুন।"
        elif lang == "hinglish":
            generic_ans = "Movement ke eccentric phase mein breathe in karein aur push karte waqt exhale karein."
        else:
            generic_ans = "Inhale steadily on the descent and exhale with control as you push back up."
            
    return RestQAResponse(
        session_id=req.session_id,
        language=lang,
        answer=generic_ans,
        credit_audit=_estimate_credit_audit(raw_payload_bytes, 180, 40)
    )
